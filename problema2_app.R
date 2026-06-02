
# Problema 2: Aplicație Shiny – Transformări de variabile
#             aleatoare continue (unidimensional + bidimensional)

# Pachete necesare:
#   shiny, bslib, ggplot2, dplyr, MASS, patchwork
# Instalare (o singură dată):
#   install.packages(c("shiny","bslib","ggplot2","dplyr","MASS","patchwork"))


library(shiny)
library(bslib)
library(ggplot2)
library(dplyr)
library(MASS)       # mvrnorm – repartiție normală bidimensională
library(patchwork)  # combinare grafice


# FUNCȚII AJUTĂTOARE


# Generează eșantion din repartiția aleasă
generate_sample <- function(dist, n, params) {
  switch(dist,
         "Normal"   = rnorm(n, mean = params$mu, sd = params$sigma),
         "Exp"      = rexp(n, rate = params$lambda),
         "Uniform"  = runif(n, min = params$a, max = params$b),
         "Gamma"    = rgamma(n, shape = params$alpha, scale = params$theta)
  )
}

# Densitatea teoretică pentru suprapunere
density_fun <- function(dist, params) {
  switch(dist,
         "Normal"  = function(x) dnorm(x, mean = params$mu, sd = params$sigma),
         "Exp"     = function(x) dexp(x, rate = params$lambda),
         "Uniform" = function(x) dunif(x, min = params$a, max = params$b),
         "Gamma"   = function(x) dgamma(x, shape = params$alpha, scale = params$theta)
  )
}

# Aplică transformarea g(X); tratează cazuri nedefinite
apply_transform <- function(x, g) {
  switch(g,
         "x^2"      = x^2,
         "|x|"      = abs(x),
         "log(x)"   = {
           # log definit doar pentru x > 0; valorile ≤ 0 → NA
           ifelse(x > 0, log(x), NA_real_)
         },
         "exp(x)"   = exp(x),
         "sigmoid"  = 1 / (1 + exp(-x))
  )
}

# Transformare etichetă lizibilă
g_label <- function(g) {
  switch(g,
         "x^2"     = "g(x) = x²",
         "|x|"     = "g(x) = |x|",
         "log(x)"  = "g(x) = log(x)",
         "exp(x)"  = "g(x) = eˣ",
         "sigmoid" = "g(x) = 1/(1+e⁻ˣ)"
  )
}

# Calculează statistici descriptive
desc_stats <- function(x) {
  x_clean <- x[!is.na(x)]
  list(
    n       = length(x_clean),
    na_cnt  = sum(is.na(x)),
    mean    = mean(x_clean),
    var     = var(x_clean),
    sd      = sd(x_clean),
    min     = min(x_clean),
    q1      = quantile(x_clean, 0.25),
    median  = median(x_clean),
    q3      = quantile(x_clean, 0.75),
    max     = max(x_clean)
  )
}

# Interpretare automată a transformării
auto_interpret <- function(x, y, g) {
  y_clean <- y[!is.na(y)]
  msgs <- character(0)
  
  # Strict pozitiv?
  if (all(y_clean >= 0, na.rm = TRUE) && !all(x >= 0))
    msgs <- c(msgs, "Transformarea a produs valori strict pozitive (domeniu modificat).")
  
  # Simetrie: comparăm skewness simplu
  skew <- function(v) mean((v - mean(v))^3) / sd(v)^3
  if (!all(x >= 0)) {  # x are și valori negative → are sens să vorbim de simetrie
    sk_x <- skew(x[!is.na(x)])
    sk_y <- skew(y_clean)
    if (abs(sk_y) > abs(sk_x) + 0.5)
      msgs <- c(msgs, "Transformarea a modificat simetria distribuției (asimetrie crescută).")
  }
  
  # Comprimare valori mari (dispersie scăzută față de x)?
  if (g == "sigmoid")
    msgs <- c(msgs, "Transformarea a comprimat valorile în intervalul (0, 1).")
  
  # Accentuarea extremelor
  if (g %in% c("x^2", "exp(x)"))
    msgs <- c(msgs, "Transformarea a accentuat valorile extreme.")
  
  # log – valori eliminate
  if (g == "log(x)" && sum(is.na(y)) > 0)
    msgs <- c(msgs, paste0(sum(is.na(y)),
                           " valori au fost eliminate (x ≤ 0, log nedefinit)."))
  
  if (length(msgs) == 0)
    msgs <- " Transformarea nu a modificat semnificativ caracterul distribuției."
  
  paste(msgs, collapse = "\n")
}

# ============================================================
# UI
# ============================================================

ui <- page_navbar(
  title = "Transformări de V.A. Continue",
  theme = bs_theme(
    bootswatch = "flatly",

    base_font  = font_google("IBM Plex Sans")
  ),
  
  # ---- TAB 1: Unidimensional --------------------------------
  nav_panel(
    "Unidimensional",
    layout_sidebar(
      sidebar = sidebar(
        width = 280,
        h5("Configurare"),
        hr(),
        
        # Repartiție
        selectInput("dist", "Repartiția lui X:",
                    choices = c("Normal", "Exp", "Uniform", "Gamma"),
                    selected = "Normal"),
        
        # Parametri repartiție (condiționali)
        conditionalPanel("input.dist == 'Normal'",
                         numericInput("mu",    "μ (medie)",   value = 0,   step = 0.5),
                         numericInput("sigma", "σ (dev.std)", value = 1,   min = 0.01, step = 0.5)
        ),
        conditionalPanel("input.dist == 'Exp'",
                         numericInput("lambda", "λ (rată)", value = 1, min = 0.01, step = 0.1)
        ),
        conditionalPanel("input.dist == 'Uniform'",
                         numericInput("a", "a (min)", value = 0, step = 0.5),
                         numericInput("b", "b (max)", value = 1, step = 0.5)
        ),
        conditionalPanel("input.dist == 'Gamma'",
                         numericInput("alpha", "α (shape)", value = 2,   min = 0.01, step = 0.5),
                         numericInput("theta", "θ (scale)", value = 1,   min = 0.01, step = 0.5)
        ),
        
        hr(),
        numericInput("n", "Dimensiunea eșantionului (n):",
                     value = 1000, min = 50, max = 50000, step = 100),
        
        hr(),
        selectInput("g_transform", "Transformarea g(x):",
                    choices = c("x^2", "|x|", "log(x)", "exp(x)", "sigmoid"),
                    selected = "x^2"),
        
        hr(),
        actionButton("simulate_1d", "Simulează",
                     class = "btn-primary w-100")
      ),
      
      # Zona principală
      navset_tab(
        nav_panel("Distribuția lui X",
                  plotOutput("plot_x", height = "380px"),
                  hr(),
                  h6("Statistici descriptive pentru X:"),
                  tableOutput("stats_x")
        ),
        nav_panel("Distribuția lui Y = g(X)",
                  plotOutput("plot_y", height = "380px"),
                  hr(),
                  h6("Statistici descriptive pentru Y:"),
                  tableOutput("stats_y"),
                  hr(),
                  h6(" Interpretare automată:"),
                  verbatimTextOutput("interpretation")
        ),
        nav_panel("Comparație X vs Y",
                  plotOutput("plot_compare", height = "500px")
        )
      )
    )
  ),
  
  # ---- TAB 2: Bidimensional ---------------------------------
  nav_panel(
    "Bidimensional",
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        h5("Configurare 2D"),
        hr(),
        
        radioButtons("gen_mode", "Mod de generare (X, Y):",
                     choices = c("Independente" = "indep",
                                 "Normal bivariat (ρ)" = "biv"),
                     selected = "indep"),
        
        # Parametri independenți
        conditionalPanel("input.gen_mode == 'indep'",
                         h6("Repartiția lui X:"),
                         selectInput("dist_x2", NULL,
                                     choices = c("Normal", "Exp", "Uniform", "Gamma"),
                                     selected = "Normal"),
                         conditionalPanel("input.dist_x2 == 'Normal'",
                                          numericInput("mu_x2",    "μ_X",  value = 0, step = 0.5),
                                          numericInput("sigma_x2", "σ_X",  value = 1, min = 0.01, step = 0.5)
                         ),
                         conditionalPanel("input.dist_x2 == 'Exp'",
                                          numericInput("lambda_x2", "λ_X", value = 1, min = 0.01, step = 0.1)
                         ),
                         conditionalPanel("input.dist_x2 == 'Uniform'",
                                          numericInput("a_x2", "a_X", value = 0, step = 0.5),
                                          numericInput("b_x2", "b_X", value = 1, step = 0.5)
                         ),
                         conditionalPanel("input.dist_x2 == 'Gamma'",
                                          numericInput("alpha_x2", "α_X", value = 2, min = 0.01, step = 0.5),
                                          numericInput("theta_x2", "θ_X", value = 1, min = 0.01, step = 0.5)
                         ),
                         
                         hr(),
                         h6("Repartiția lui Y:"),
                         selectInput("dist_y2", NULL,
                                     choices = c("Normal", "Exp", "Uniform", "Gamma"),
                                     selected = "Normal"),
                         conditionalPanel("input.dist_y2 == 'Normal'",
                                          numericInput("mu_y2",    "μ_Y",  value = 0, step = 0.5),
                                          numericInput("sigma_y2", "σ_Y",  value = 1, min = 0.01, step = 0.5)
                         ),
                         conditionalPanel("input.dist_y2 == 'Exp'",
                                          numericInput("lambda_y2", "λ_Y", value = 1, min = 0.01, step = 0.1)
                         ),
                         conditionalPanel("input.dist_y2 == 'Uniform'",
                                          numericInput("a_y2", "a_Y", value = 0, step = 0.5),
                                          numericInput("b_y2", "b_Y", value = 1, step = 0.5)
                         ),
                         conditionalPanel("input.dist_y2 == 'Gamma'",
                                          numericInput("alpha_y2", "α_Y", value = 2, min = 0.01, step = 0.5),
                                          numericInput("theta_y2", "θ_Y", value = 1, min = 0.01, step = 0.5)
                         )
        ),
        
        # Parametri bivariați
        conditionalPanel("input.gen_mode == 'biv'",
                         numericInput("biv_mu_x",    "μ_X",  value = 0,   step = 0.5),
                         numericInput("biv_mu_y",    "μ_Y",  value = 0,   step = 0.5),
                         numericInput("biv_sigma_x", "σ_X",  value = 1,   min = 0.01, step = 0.5),
                         numericInput("biv_sigma_y", "σ_Y",  value = 1,   min = 0.01, step = 0.5),
                         sliderInput("rho", "Coeficient de corelație ρ:",
                                     min = -0.99, max = 0.99, value = 0, step = 0.01)
        ),
        
        hr(),
        numericInput("n2", "n (eșantion):",
                     value = 1000, min = 50, max = 50000, step = 100),
        
        selectInput("h_transform", "Transformarea h(X, Y):",
                    choices = c("X + Y"           = "sum",
                                "X - Y"           = "diff",
                                "X * Y"           = "prod",
                                "sqrt(X²+Y²)"     = "euclid"),
                    selected = "sum"),
        
        hr(),
        actionButton("simulate_2d", "Simulează",
                     class = "btn-primary w-100")
      ),
      
      navset_tab(
        nav_panel("Scatter (X, Y)",
                  plotOutput("scatter_xy", height = "420px")
        ),
        nav_panel("Histograme X, Y, Z",
                  plotOutput("hist_xyz", height = "520px")
        ),
        nav_panel("Statistici",
                  h6("Statistici descriptive:"),
                  tableOutput("stats_2d"),
                  hr(),
                  h6("Covarianță și corelație:"),
                  tableOutput("cov_cor")
        )
      )
    )
  )
)

# ============================================================
# SERVER
# ============================================================

server <- function(input, output, session) {
  
  # ----------------------------------------------------------
  # VALIDARE parametri unidimensional
  # ----------------------------------------------------------
  validate_params_1d <- function() {
    validate(
      need(input$n >= 50, "n trebuie să fie cel puțin 50."),
      need(input$dist != "Normal"  || input$sigma > 0,
           "σ trebuie să fie strict pozitiv."),
      need(input$dist != "Exp"     || input$lambda > 0,
           "λ trebuie să fie strict pozitiv."),
      need(input$dist != "Uniform" || input$a < input$b,
           "Trebuie a < b pentru repartiția Uniformă."),
      need(input$dist != "Gamma"   || (input$alpha > 0 && input$theta > 0),
           "α și θ trebuie să fie strict pozitive.")
    )
  }
  
  # ----------------------------------------------------------
  # DATELE reactive – unidimensional
  # ----------------------------------------------------------
  sim_data_1d <- eventReactive(input$simulate_1d, {
    validate_params_1d()
    
    # Construiește lista parametrilor
    params <- list(
      mu = input$mu, sigma = input$sigma,
      lambda = input$lambda,
      a = input$a, b = input$b,
      alpha = input$alpha, theta = input$theta
    )
    
    x_vals <- generate_sample(input$dist, input$n, params)
    y_vals <- apply_transform(x_vals, input$g_transform)
    
    list(
      x      = x_vals,
      y      = y_vals,
      dist   = input$dist,
      g      = input$g_transform,
      params = params,
      n      = input$n
    )
  })
  
  # ----------------------------------------------------------
  # PLOT X cu densitate teoretică suprapusă
  # ----------------------------------------------------------
  output$plot_x <- renderPlot({
    d <- sim_data_1d()
    df <- data.frame(x = d$x)
    dens_fn <- density_fun(d$dist, d$params)
    
    # Grila pentru densitate teoretică
    x_grid <- seq(min(d$x), max(d$x), length.out = 500)
    df_dens <- data.frame(x = x_grid, y = dens_fn(x_grid))
    
    ggplot(df, aes(x = x)) +
      geom_histogram(aes(y = after_stat(density)), bins = 50,
                     fill = "#4A90D9", color = "white", alpha = 0.75) +
      geom_line(data = df_dens, aes(x = x, y = y),
                color = "#E74C3C", linewidth = 1.2) +
      labs(title = paste0("Distribuția lui X ~ ", d$dist,
                          " (n = ", d$n, ")"),
           subtitle = "Histogramă + densitate teoretică (roșu)",
           x = "X", y = "Densitate") +
      theme_minimal(base_size = 13)
  })
  
  # ----------------------------------------------------------
  # STATISTICI X
  # ----------------------------------------------------------
  output$stats_x <- renderTable({
    d <- sim_data_1d()
    s <- desc_stats(d$x)
    data.frame(
      Statistica = c("n", "Medie", "Varianță", "Dev.Std",
                     "Min", "Q1", "Mediană", "Q3", "Max"),
      Valoare    = round(c(s$n, s$mean, s$var, s$sd,
                           s$min, s$q1, s$median, s$q3, s$max), 4)
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  # ----------------------------------------------------------
  # PLOT Y
  # ----------------------------------------------------------
  output$plot_y <- renderPlot({
    d  <- sim_data_1d()
    y_clean <- d$y[!is.na(d$y)]
    df <- data.frame(y = y_clean)
    
    ggplot(df, aes(x = y)) +
      geom_histogram(aes(y = after_stat(density)), bins = 50,
                     fill = "#27AE60", color = "white", alpha = 0.75) +
      geom_density(color = "#E74C3C", linewidth = 1.2, adjust = 1.5) +
      labs(title = paste0("Distribuția lui Y = ", g_label(d$g)),
           subtitle = paste0("n valid = ", length(y_clean),
                             if (sum(is.na(d$y)) > 0)
                               paste0("  |  Eliminate (NA): ", sum(is.na(d$y)))
                             else ""),
           x = "Y", y = "Densitate") +
      theme_minimal(base_size = 13)
  })
  
  # ----------------------------------------------------------
  # STATISTICI Y
  # ----------------------------------------------------------
  output$stats_y <- renderTable({
    d <- sim_data_1d()
    s <- desc_stats(d$y)
    data.frame(
      Statistica = c("n valid", "NA eliminate", "Medie", "Varianță", "Dev.Std",
                     "Min", "Q1", "Mediană", "Q3", "Max"),
      Valoare    = round(c(s$n, s$na_cnt, s$mean, s$var, s$sd,
                           s$min, s$q1, s$median, s$q3, s$max), 4)
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  # ----------------------------------------------------------
  # INTERPRETARE AUTOMATĂ
  # ----------------------------------------------------------
  output$interpretation <- renderText({
    d <- sim_data_1d()
    auto_interpret(d$x, d$y, d$g)
  })
  
  # ----------------------------------------------------------
  # PLOT COMPARATIV X vs Y
  # ----------------------------------------------------------
  output$plot_compare <- renderPlot({
    d <- sim_data_1d()
    y_clean <- d$y[!is.na(d$y)]
    
    p1 <- ggplot(data.frame(v = d$x), aes(x = v)) +
      geom_histogram(aes(y = after_stat(density)), bins = 50,
                     fill = "#4A90D9", color = "white", alpha = 0.8) +
      geom_density(color = "#2C3E50", linewidth = 1) +
      labs(title = paste0("X ~ ", d$dist), x = "X", y = "Densitate") +
      theme_minimal(base_size = 12)
    
    p2 <- ggplot(data.frame(v = y_clean), aes(x = v)) +
      geom_histogram(aes(y = after_stat(density)), bins = 50,
                     fill = "#27AE60", color = "white", alpha = 0.8) +
      geom_density(color = "#2C3E50", linewidth = 1) +
      labs(title = paste0("Y = ", g_label(d$g)), x = "Y", y = "Densitate") +
      theme_minimal(base_size = 12)
    
    p1 / p2 +
      plot_annotation(title = "Comparație: distribuția lui X față de Y = g(X)",
                      theme = theme(plot.title = element_text(size = 14, face = "bold")))
  })
  
  # ===========================================================
  # BIDIMENSIONAL
  # ===========================================================
  
  # Validare parametri 2D
  validate_params_2d <- function() {
    validate(
      need(input$n2 >= 50, "n trebuie să fie cel puțin 50."),
      need(input$gen_mode != "biv" || (input$rho > -1 && input$rho < 1),
           "ρ trebuie să fie strict între -1 și 1."),
      need(input$gen_mode != "biv" || input$biv_sigma_x > 0,
           "σ_X trebuie să fie strict pozitiv."),
      need(input$gen_mode != "biv" || input$biv_sigma_y > 0,
           "σ_Y trebuie să fie strict pozitiv."),
      need(input$gen_mode != "indep" || input$dist_x2 != "Uniform" ||
             input$a_x2 < input$b_x2, "Trebuie a_X < b_X."),
      need(input$gen_mode != "indep" || input$dist_y2 != "Uniform" ||
             input$a_y2 < input$b_y2, "Trebuie a_Y < b_Y.")
    )
  }
  
  # Date reactive 2D
  sim_data_2d <- eventReactive(input$simulate_2d, {
    validate_params_2d()
    n <- input$n2
    
    if (input$gen_mode == "indep") {
      # Generare independentă
      params_x <- list(mu = input$mu_x2, sigma = input$sigma_x2,
                       lambda = input$lambda_x2,
                       a = input$a_x2, b = input$b_x2,
                       alpha = input$alpha_x2, theta = input$theta_x2)
      params_y <- list(mu = input$mu_y2, sigma = input$sigma_y2,
                       lambda = input$lambda_y2,
                       a = input$a_y2, b = input$b_y2,
                       alpha = input$alpha_y2, theta = input$theta_y2)
      x_v <- generate_sample(input$dist_x2, n, params_x)
      y_v <- generate_sample(input$dist_y2, n, params_y)
      rho_label <- "Independente"
    } else {
      # Normal bivariat
      mu_vec  <- c(input$biv_mu_x, input$biv_mu_y)
      sig_mat <- matrix(c(
        input$biv_sigma_x^2,
        input$rho * input$biv_sigma_x * input$biv_sigma_y,
        input$rho * input$biv_sigma_x * input$biv_sigma_y,
        input$biv_sigma_y^2
      ), nrow = 2)
      samp    <- mvrnorm(n, mu = mu_vec, Sigma = sig_mat)
      x_v     <- samp[, 1]
      y_v     <- samp[, 2]
      rho_label <- paste0("Normal bivariat, ρ = ", input$rho)
    }
    
    # Transformare Z = h(X, Y)
    z_v <- switch(input$h_transform,
                  "sum"    = x_v + y_v,
                  "diff"   = x_v - y_v,
                  "prod"   = x_v * y_v,
                  "euclid" = sqrt(x_v^2 + y_v^2)
    )
    
    h_label <- switch(input$h_transform,
                      "sum"    = "Z = X + Y",
                      "diff"   = "Z = X − Y",
                      "prod"   = "Z = X · Y",
                      "euclid" = "Z = √(X²+Y²)"
    )
    
    list(x = x_v, y = y_v, z = z_v,
         rho_label = rho_label, h_label = h_label, n = n,
         mode = input$gen_mode, rho = input$rho)
  })
  
  # Scatter (X, Y)
  output$scatter_xy <- renderPlot({
    d <- sim_data_2d()
    df <- data.frame(x = d$x, y = d$y)
    
    # Subsamplare vizuală dacă n mare
    df_plot <- if (nrow(df) > 3000) df[sample(nrow(df), 3000), ] else df
    
    ggplot(df_plot, aes(x = x, y = y)) +
      geom_point(alpha = 0.3, color = "#2C3E7A", size = 1) +
      geom_smooth(method = "lm", se = TRUE, color = "#E74C3C",
                  linewidth = 1.2) +
      labs(title = paste0("Scatterplot (X, Y)  –  ", d$rho_label),
           subtitle = paste0("r empiric = ",
                             round(cor(d$x, d$y), 4)),
           x = "X", y = "Y") +
      theme_minimal(base_size = 13)
  })
  
  # Histograme X, Y, Z
  output$hist_xyz <- renderPlot({
    d <- sim_data_2d()
    
    p_x <- ggplot(data.frame(v = d$x), aes(x = v)) +
      geom_histogram(aes(y = after_stat(density)), bins = 40,
                     fill = "#4A90D9", color = "white", alpha = 0.8) +
      geom_density(color = "#2C3E50", linewidth = 1) +
      labs(title = "Distribuția lui X", x = "X", y = "Densitate") +
      theme_minimal(base_size = 11)
    
    p_y <- ggplot(data.frame(v = d$y), aes(x = v)) +
      geom_histogram(aes(y = after_stat(density)), bins = 40,
                     fill = "#F39C12", color = "white", alpha = 0.8) +
      geom_density(color = "#2C3E50", linewidth = 1) +
      labs(title = "Distribuția lui Y", x = "Y", y = "Densitate") +
      theme_minimal(base_size = 11)
    
    p_z <- ggplot(data.frame(v = d$z), aes(x = v)) +
      geom_histogram(aes(y = after_stat(density)), bins = 40,
                     fill = "#27AE60", color = "white", alpha = 0.8) +
      geom_density(color = "#2C3E50", linewidth = 1) +
      labs(title = paste0("Distribuția lui ", d$h_label),
           x = "Z", y = "Densitate") +
      theme_minimal(base_size = 11)
    
    (p_x | p_y) / p_z +
      plot_annotation(
        title   = paste0("Histograme X, Y, Z  –  ", d$rho_label),
        caption = d$h_label,
        theme   = theme(plot.title = element_text(size = 14, face = "bold"))
      )
  })
  
  # Statistici 2D
  output$stats_2d <- renderTable({
    d <- sim_data_2d()
    sx <- desc_stats(d$x)
    sy <- desc_stats(d$y)
    sz <- desc_stats(d$z)
    
    data.frame(
      Statistica = c("Medie", "Varianță", "Dev.Std", "Min", "Q1",
                     "Mediană", "Q3", "Max"),
      X = round(c(sx$mean, sx$var, sx$sd, sx$min, sx$q1,
                  sx$median, sx$q3, sx$max), 4),
      Y = round(c(sy$mean, sy$var, sy$sd, sy$min, sy$q1,
                  sy$median, sy$q3, sy$max), 4),
      Z = round(c(sz$mean, sz$var, sz$sd, sz$min, sz$q1,
                  sz$median, sz$q3, sz$max), 4)
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
  
  # Covarianță și corelație
  output$cov_cor <- renderTable({
    d <- sim_data_2d()
    data.frame(
      Indicator = c("Covarianța Cov(X, Y)", "Corelația Cor(X, Y)"),
      Valoare   = round(c(cov(d$x, d$y), cor(d$x, d$y)), 6)
    )
  }, striped = TRUE, hover = TRUE, bordered = TRUE)
}


# PORNIRE APLICAȚIE

shinyApp(ui = ui, server = server)