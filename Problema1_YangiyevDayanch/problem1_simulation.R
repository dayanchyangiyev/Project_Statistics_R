# Instalare pachete dacă lipsesc
packages <- c("dplyr", "purrr", "tibble", "readr", "lubridate", "ggplot2", "patchwork")
new_packages <- packages[!(packages %in% installed.packages()[, "Package"])]
if (length(new_packages) > 0) {
  install.packages(new_packages, repos = "https://cloud.r-project.org", INSTALL_opts = c("--no-lock"))
}

library(dplyr)
library(purrr)
library(tibble)
library(readr)
library(lubridate)
library(ggplot2)
library(patchwork)

# Setări inițiale
set.seed(123)
OUTPUT_DIR <- "outputs_problem1"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

# Parametrii simulării
DAYS <- 365
REPETITIONS <- 1000
P_LEVELS <- c(0.001, 0.005, 0.02)
CHECK_PERCENTAGES <- c(0.01, 0.05, 0.10, 0.20, 0.30)
COST_C1 <- 1    # cost per verificare
COST_C2 <- 100  # cost per eveniment nedetectat

# 1. Funcție pentru simularea traficului zilnic (cereri de acces)
simulate_daily_requests <- function(date) {
  # Identificăm dacă ziua este weekend (Sâmbătă sau Duminică)
  is_weekend <- wday(date) %in% c(1, 7) 
  
  # Media cererilor (lambda pentru Poisson) depinde de tipul zilei
  # Weekend-urile au de obicei un trafic mai scăzut
  lambda <- if (is_weekend) 800 else 1200
  
  # Simulăm evenimente rare de trafic extrem (spike-uri)
  # Există o șansă de 5% ca traficul să crească brusc cu un factor între 1.5 și 2.5
  if (runif(1) < 0.05) lambda <- lambda * runif(1, 1.5, 2.5)
  
  # Generăm numărul total de cereri folosind distribuția Poisson
  # Poisson este ideală pentru numărarea evenimentelor independente într-un interval fix
  total_requests <- rpois(1, lambda)
  return(max(1, total_requests)) # Ne asigurăm că avem cel puțin o cerere
}

# 2. Funcție pentru determinarea ratei de verificare în funcție de strategia aleasă
get_check_rate <- function(requests, threshold_75, threshold_90, strategy = "adaptive") {
  # Strategia 'random_fixed': verifică mereu un procent fix (5%) indiferent de volum
  if (strategy == "random_fixed") return(0.05)
  
  # Definirea ratelor de bază și a pragurilor pentru strategiile adaptive
  base_rate <- 0.05
  rate_75 <- if (strategy == "aggressive_adaptive") 0.15 else 0.10
  rate_90 <- if (strategy == "aggressive_adaptive") 0.30 else 0.20
  
  # Strategia adaptivă: crește efortul de verificare când volumul de trafic este neobișnuit de mare
  # Dacă traficul depășește percentila 90 (top 10% cele mai aglomerate zile)
  if (requests > threshold_90) return(rate_90)
  # Dacă traficul depășește percentila 75
  if (requests > threshold_75) return(rate_75)
  
  # Trafic normal (sub percentila 75)
  return(base_rate)
}

# 3. Funcție principală pentru simularea activității pe parcursul unui an întreg
simulate_year <- function(p_suspicious, strategy_name) {
  # Generăm secvența de date pentru un an calendaristic
  dates <- seq(as.Date("2024-01-01"), by = "day", length.out = DAYS)
  
  # Construim dataframe-ul de bază cu numărul de cereri zilnice
  df <- tibble(date = dates) %>%
    mutate(total_requests = map_dbl(date, simulate_daily_requests))
  
  # Calculăm pragurile statistice (percentilele) pentru acest an specific
  # Acestea sunt folosite de strategiile adaptive pentru a detecta zilele aglomerate
  t75 <- quantile(df$total_requests, 0.75)
  t90 <- quantile(df$total_requests, 0.90)
  
  df <- df %>%
    mutate(
      # Numărul de cereri suspecte: modelat prin distribuție Binomială
      # Fiecare cerere are o probabilitate 'p_suspicious' de a fi suspectă
      suspicious_requests = rbinom(n(), size = total_requests, prob = p_suspicious),
      normal_requests = total_requests - suspicious_requests,
      
      # Aplicăm strategia de verificare pentru a obține rata de eșantionare zilnică
      check_rate = map_dbl(total_requests, ~get_check_rate(.x, t75, t90, strategy_name)),
      # Numărul efectiv de cereri verificate (eșantionul)
      checked_requests = floor(total_requests * check_rate)
    )
  
  # LOGICA DE DETECȚIE: Modelăm procesul folosind Distribuția Hipergeometrică
  # De ce Hipergeometrică? Pentru că extragem un eșantion FĂRĂ repunere:
  # - m = succese disponibile (cereri suspecte totale)
  # - n = eșecuri disponibile (cereri normale totale)
  # - k = numărul de trageri/verificări efectuate
  detected <- numeric(DAYS)
  for(i in 1:DAYS) {
    if (df$suspicious_requests[i] > 0 && df$checked_requests[i] > 0) {
      detected[i] <- rhyper(1, 
                           m = df$suspicious_requests[i], 
                           n = df$total_requests[i] - df$suspicious_requests[i], 
                           k = df$checked_requests[i])
    } else {
      detected[i] <- 0
    }
  }
  
  df$detected_suspicious <- detected
  
  # Calculăm pierderile (cererile suspecte care au trecut neverificate) și costurile totale
  df <- df %>%
    mutate(
      undetected_suspicious = suspicious_requests - detected_suspicious,
      # Costul total = (cost verificare unitară * nr verificări) + (penalitate per eșec * nr nedetectate)
      cost = COST_C1 * checked_requests + COST_C2 * undetected_suspicious
    )
  
  return(df)
}

# 4. Funcție pentru calcularea indicatorilor de performanță (KPIs)
summarize_one_year <- function(df) {
  df %>%
    summarise(
      # Probabilitatea ca sistemul să detecteze măcar o problemă într-o zi (sau să fie o zi curată)
      prob_detection_daily = mean(detected_suspicious > 0 | suspicious_requests == 0),
      
      # Indicator critic: Cât de des prindem atacatorii atunci când aceștia chiar există
      prob_detect_if_exists = mean(detected_suspicious[suspicious_requests > 0] > 0),
      
      # Proporția medie de captură (Recall/Sensibilitate)
      avg_prop_detected = mean(ifelse(suspicious_requests > 0, detected_suspicious / suspicious_requests, 1)),
      avg_prop_undetected = 1 - avg_prop_detected,
      
      # Resurse utilizate (medie verificări pe zi)
      avg_checks = mean(checked_requests),
      
      # Eficiența resurselor: câte cereri suspecte găsim per fiecare verificare efectuată
      efficiency = sum(detected_suspicious) / sum(checked_requests),
      
      # Impactul financiar mediu zilnic
      avg_cost = mean(cost)
    )
}

# 5. Funcție pentru execuția simulărilor de tip Monte Carlo (Repetări multiple)
# Aceasta rulează simularea de mii de ori pentru a obține rezultate stabile statistic
run_repeated_simulations <- function() {
  results <- list()
  counter <- 1
  
  strategies <- c("random_fixed", "adaptive", "aggressive_adaptive")
  
  for (p in P_LEVELS) {
    for (strat in strategies) {
      cat(sprintf("Rulăm Simulări Monte Carlo (Repetiții=%d): p=%s, strategie=%s\n", REPETITIONS, p, strat))
      
      # Executăm repetițiile și colectăm rezultatele sumarizate pentru fiecare an
      rep_data <- replicate(REPETITIONS, {
        sim <- simulate_year(p, strat)
        summarize_one_year(sim)
      }, simplify = FALSE)
      
      # Combinăm rezultatele într-un format tabelar (tibble)
      results[[counter]] <- bind_rows(rep_data) %>%
        mutate(p = p, strategy = strat)
      counter <- counter + 1
    }
  }
  
  return(bind_rows(results))
}

# 6. Studiu privind impactul procentului de verificare asupra probabilității de detecție
run_checking_percentage_study <- function() {
  results <- list()
  counter <- 1
  
  for (p in P_LEVELS) {
    for (perc in CHECK_PERCENTAGES) {
      # Pentru fiecare configurație, rulăm un mini-experiment de 100 de ani pentru medie
      rep_probs <- replicate(100, {
        dates <- seq(as.Date("2024-01-01"), by = "day", length.out = DAYS)
        total <- sapply(dates, simulate_daily_requests)
        suspicious <- rbinom(DAYS, size = total, prob = p)
        checked <- floor(total * perc)
        
        detected <- numeric(DAYS)
        for(i in 1:DAYS) {
          if (suspicious[i] > 0 && checked[i] > 0) {
            detected[i] <- rhyper(1, m = suspicious[i], n = total[i] - suspicious[i], k = checked[i])
          }
        }
        # Calculăm rata de succes a detecției în zilele cu incidente
        mean(detected[suspicious > 0] > 0)
      })
      
      results[[counter]] <- tibble(p = p, check_perc = perc, prob_detect = mean(rep_probs))
      counter <- counter + 1
    }
  }
  return(bind_rows(results))
}

# 7. Generare vizualizări (Grafice ggplot2)
create_plots <- function(sim_example, summary_stats, perc_study) {
  # Histograma cererilor suspecte zilnice
  p1 <- ggplot(sim_example, aes(x = suspicious_requests)) +
    geom_histogram(fill = "steelblue", bins = 30, color = "white") +
    labs(title = "Distribuția cererilor suspecte/zi", x = "Nr. cereri", y = "Frecvență") +
    theme_minimal()

  # Histograma cererilor detectate zilnice
  p2 <- ggplot(sim_example, aes(x = detected_suspicious)) +
    geom_histogram(fill = "darkgreen", bins = 30, color = "white") +
    labs(title = "Distribuția cererilor detectate/zi", x = "Nr. detectate", y = "Frecvență") +
    theme_minimal()

  # Comparare probabilități detecție între strategii
  p3 <- ggplot(summary_stats, aes(x = strategy, y = prob_detect_if_exists, fill = strategy)) +
    stat_summary(fun = mean, geom = "bar") +
    facet_wrap(~p) +
    labs(title = "Probabilitatea de detecție după strategie și p", y = "Probabilitate") +
    theme_minimal() + theme(axis.text.x = element_text(angle = 45, hjust = 1))

  # Vizualizarea evoluției pe prima lună (ianuarie)
  p4 <- sim_example %>%
    filter(month(date) == 1) %>%
    ggplot(aes(x = date)) +
    geom_line(aes(y = suspicious_requests, color = "Suspecte")) +
    geom_point(aes(y = detected_suspicious, color = "Detectate")) +
    labs(title = "Evoluție ianuarie: Suspecte vs Detectate", y = "Număr", color = "Tip") +
    theme_minimal()

  # Analiza sensibilității: Probabilitate vs Intensitate verificare
  p5 <- ggplot(perc_study, aes(x = check_perc, y = prob_detect, color = as.factor(p))) +
    geom_line() + geom_point() +
    labs(title = "Probabilitate detecție vs % Verificare", x = "% Verificat", y = "Probabilitate", color = "p") +
    theme_minimal()

  # Compararea costurilor economice între strategii
  p6 <- ggplot(summary_stats, aes(x = strategy, y = avg_cost, fill = strategy)) +
    stat_summary(fun = mean, geom = "bar") +
    facet_wrap(~p) +
    labs(title = "Cost mediu pe zi după strategie", y = "Cost (Unități)") +
    theme_minimal() + theme(axis.text.x = element_text(angle = 45, hjust = 1))

  # Salvarea graficelor pe disc
  ggsave(file.path(OUTPUT_DIR, "hist_suspicious.png"), p1)
  ggsave(file.path(OUTPUT_DIR, "hist_detected.png"), p2)
  ggsave(file.path(OUTPUT_DIR, "strategy_comparison.png"), p3)
  ggsave(file.path(OUTPUT_DIR, "daily_evolution.png"), p4)
  ggsave(file.path(OUTPUT_DIR, "prob_vs_percent.png"), p5)
  ggsave(file.path(OUTPUT_DIR, "cost_comparison.png"), p6)
  
  # Dashboard compozit folosind pachetul patchwork
  combined <- (p1 + p2) / (p3 + p5)
  ggsave(file.path(OUTPUT_DIR, "dashboard_summary.png"), combined, width = 12, height = 10)
}

# 8. Afișarea concluziilor practice în consolă
print_conclusion <- function(summary_stats) {
  # Găsim strategia cu cea mai mare probabilitate de detecție
  best_detect <- summary_stats %>%
    group_by(p, strategy) %>%
    summarise(m = mean(prob_detect_if_exists), .groups = "drop") %>%
    arrange(desc(m)) %>% head(1)
  
  # Găsim strategia cu cel mai mic cost total
  best_cost <- summary_stats %>%
    group_by(p, strategy) %>%
    summarise(m = mean(avg_cost), .groups = "drop") %>%
    arrange(m) %>% head(1)
  
  cat("\n--- Concluzii Practice ---\n")
  cat(sprintf("Cea mai bună strategie pentru detecție: %s (p=%s)\n", best_detect$strategy, best_detect$p))
  cat(sprintf("Cea mai eficientă strategie (cost minim): %s (p=%s)\n", best_cost$strategy, best_cost$p))
  cat("Observație: Verificarea unui procent mic (5%) este adesea insuficientă pentru evenimente foarte rare (p=0.001).\n")
}

# BLOCUL DE EXECUȚIE

# 1. Generăm un an exemplu pentru export și grafice de bază
example_sim <- simulate_year(0.005, "adaptive")
write_csv(example_sim, file.path(OUTPUT_DIR, "yearly_simulation_example.csv"))

# 2. Rulăm simulările Monte Carlo exhaustive (aceasta poate dura câteva secunde)
full_summary <- run_repeated_simulations()
write_csv(full_summary, file.path(OUTPUT_DIR, "repeated_simulation_summary.csv"))

# 3. Calculăm statisticile agregate (medii și deviații standard) pentru raportul final
strat_summary <- full_summary %>%
  group_by(p, strategy) %>%
  summarise(across(everything(), list(mean = mean, sd = sd)), .groups = "drop")
write_csv(strat_summary, file.path(OUTPUT_DIR, "strategy_summary.csv"))

# 4. Rulăm studiul parametric privind procentul de verificare
perc_study_data <- run_checking_percentage_study()
write_csv(perc_study_data, file.path(OUTPUT_DIR, "checking_percentage_study.csv"))

# 5. Generăm toate vizualizările și afișăm concluziile
create_plots(example_sim, full_summary, perc_study_data)
print_conclusion(full_summary)

cat("\nSimulare finalizată cu succes. Rezultatele au fost salvate în folderul:", OUTPUT_DIR, "\n")
