# Problem 2 Documentation Guide (Copy-Paste Template)

## 1. Purpose of this file
*Note for student: This file contains the exact text you can copy and paste directly into your final Word document. Follow the brackets `[like this]` to know when you need to insert a screenshot or type a small detail.*

---

## Page 1: Title page

**Proiect Statistică: Problema 2**
**Aplicație Shiny pentru transformări de variabile aleatoare continue**

**Echipa:** 
- [Scrie Numele și Prenumele 1 (Team Leader)]
- [Scrie Numele și Prenumele 2]
- [Scrie Numele și Prenumele 3]

**Curs:** Statistică
**Universitatea / Grupa / Anul:** [Scrie Universitatea, Grupa, Anul]

---

## Page 2: Problem description

**2. Descrierea Problemei**

Scopul acestui proiect este construirea unei aplicații interactive folosind R Shiny pentru a studia variabilele aleatoare continue. Aplicația este împărțită în două secțiuni principale:
1. **Cazul Unidimensional:** Se generează o variabilă aleatoare X dintr-o distribuție continuă cunoscută, se aplică o transformare matematică $Y = g(X)$ și se compară vizual și statistic distribuția inițială cu cea transformată.
2. **Cazul Bidimensional:** Se generează două variabile aleatoare X și Y, se construiește o nouă variabilă $Z = h(X, Y)$ și se analizează distribuțiile rezultate, corelația și covarianța acestora.

Rezultatul este un instrument educațional interactiv care permite ajustarea parametrilor în timp real și vizualizarea instantanee a impactului transformărilor matematice asupra distribuțiilor de probabilitate.

---

## Page 3: Application overview

**3. Prezentarea Generală a Aplicației**

Interfața aplicației "Transformări de V.A. Continue" este împărțită în două zone principale: panoul de control (în stânga) și zona de afișare a rezultatelor (în dreapta). Din panoul de control, utilizatorul poate seta dimensiunea eșantionului ($n$), poate alege distribuția dorită și parametrii acesteia, și poate selecta tipul de transformare dorit. 

Zona de afișare este organizată în mai multe ferestre (tab-uri) care afișează graficele și tabelele statistice.

**[INSERT SCREENSHOT HERE: Deschide aplicația și fă un screenshot întregii pagini pe tab-ul Unidimensional]**

---

## Page 4: Packages used

**4. Pachete R Utilizate**

Pentru dezvoltarea acestei aplicații au fost folosite următoarele biblioteci din R:

| Pachet | Rolul în aplicație |
| :--- | :--- |
| **shiny** | Construiește framework-ul aplicației web interactive. |
| **bslib** | Aplică o temă modernă de design ("flatly") interfeței grafice. |
| **ggplot2** | Generează graficele statistice (histograme, curbe de densitate, scatterplot-uri). |
| **dplyr** | Facilitează manipularea datelor. |
| **MASS** | Oferă funcția `mvrnorm()` pentru generarea variabilelor aleatoare din distribuția normală bivariată. |
| **patchwork** | Permite combinarea și alinierea mai multor grafice `ggplot2` în aceeași imagine. |

---

## Page 5: Code structure

**5. Structura Codului**

Codul este structurat modular, respectând formatul clasic al unei aplicații Shiny, și include următoarele componente majore:

| Funcție/Element | Scopul |
| :--- | :--- |
| `generate_sample()` | Generează numere aleatoare din distribuțiile Normală, Exponențială, Uniformă sau Gamma. |
| `density_fun()` | Calculează curba de densitate teoretică pentru a fi suprapusă peste histogramă. |
| `apply_transform()` | Aplică transformarea matematică selectată ($x^2$, \|$x$\|, $log(x)$, $exp(x)$, $sigmoid$). |
| `desc_stats()` | Calculează mediile, varianța, deviația standard și cuartilele. |
| `auto_interpret()` | Formulează automat un text descriptiv despre modul în care s-a schimbat distribuția. |
| `validate_params_1d() / 2d()` | Verifică dacă input-urile utilizatorului sunt valide din punct de vedere matematic. |
| `sim_data_1d / sim_data_2d` | Stochează datele simulate pentru a fi accesate rapid de toate graficele. |

---

## Page 6: One-dimensional simulation

**6. Simularea Unidimensională**

În cadrul secțiunii unidimensionale, utilizatorul poate selecta o distribuție teoretică pentru variabila de bază X. Opțiunile disponibile sunt distribuția Normală, Exponențială, Uniformă și Gamma. Tot din acest panou se alege dimensiunea eșantionului ($n$) și transformarea $g(x)$ care va fi aplicată. 

Transformările disponibile sunt: $x^2$, valoarea absolută \|$x$\|, $log(x)$, $exp(x)$ și funcția $sigmoid$.

**[INSERT SCREENSHOT HERE: Fă un screenshot doar la panoul gri din stânga (sidebar), unde sunt afișate opțiunile (Normal, mu, sigma, n=1000, g(x)=x^2)]**

---

## Page 7: Distribution of X

**7. Distribuția variabilei X**

Variabila X este generată folosind funcțiile R de bază (`rnorm`, `rexp`, `runif`, `rgamma`). Histogramelor rezultate li se suprapune curba teoretică de densitate (trasată cu roșu) pentru a vizualiza acuratețea simulării eșantionului.

De asemenea, este afișat un tabel ce conține statisticile descriptive ale eșantionului (n, Medie, Varianță, Min, Max etc.).

**[INSERT SCREENSHOT HERE: Deschide tab-ul "Distribuția lui X" și fă screenshot graficului și tabelului de sub el]**

---

## Page 8: Transformation Y = g(X)

**8. Transformarea Y = g(X)**

Odată ce X a fost generat, aplicația aplică funcția matematică selectată pentru a crea variabila Y. Rezultatul este reprezentat vizual printr-o nouă histogramă. În cazul transformărilor care au restricții de domeniu (cum ar fi logaritmul natural, definit doar pentru numere strict pozitive), aplicația identifică automat valorile invalide, le elimină din calcul și afișează numărul de valori excluse.

Un modul de "Interpretare automată" analizează datele și oferă explicații scrise cu privire la efectele transformării (ex: accentuarea extremelor, pierderea simetriei).

**[INSERT SCREENSHOT HERE: Deschide tab-ul "Distribuția lui Y = g(X)" și fă screenshot graficului, tabelului și textului de interpretare automată]**

---

## Page 9: Comparison between X and Y

**9. Comparația dintre X și Y**

Pentru a facilita o înțelegere clară a efectului matematic, aplicația folosește pachetul `patchwork` pentru a plasa graficul distribuției X și graficul distribuției Y unul sub celălalt. Astfel, orice deformare, translație sau scalare este imediat vizibilă.

**[INSERT SCREENSHOT HERE: Deschide tab-ul "Comparație X vs Y" și fă screenshot celor două grafice aliniate vertical]**

---

## Page 10: Automatic interpretation

**10. Rolul Interpretării Automate**

Sistemul automat din spatele aplicației evaluează datele pentru a oferi un context statistic rapid. Astfel:
- Pentru funcțiile $x^2$ și $exp(x)$, sistemul detectează asimetria generată și creșterea valorilor extreme.
- Pentru funcția $sigmoid$, sistemul specifică faptul că valorile au fost comprimate în intervalul $(0, 1)$.
- Pentru $log(x)$, se contorizează numărul de valori negative ignorate.
Acest sistem reduce timpul necesar interpretării rezultatelor și ajută la validarea rapidă a așteptărilor teoretice.

---

## Page 11: Input validation

**11. Reguli de Validare a Datelor**

Pentru a asigura stabilitatea matematică a aplicației, au fost incluse reguli de validare a input-ului. Dacă utilizatorul introduce parametri greșiți, aplicația returnează un mesaj explicit de eroare în loc să se oprească:
- Eșantionul $n$ trebuie să fie de minim 50.
- Deviația standard ($\sigma$) și rata ($\lambda$) trebuie să fie strict pozitive.
- Pentru distribuția Uniformă, valoarea minimă ($a$) trebuie să fie mai mică decât maximul ($b$).
- Coeficientul de corelație ($\rho$) este forțat în intervalul $(-1, 1)$.

---

## Page 12: Two-dimensional simulation

**12. Simularea Bidimensională**

Secțiunea bidimensională introduce studiul relațiilor dintre două variabile, X și Y. Există două moduri de generare:
1. **Variabile independente:** X și Y sunt generate complet separat, având chiar și posibilitatea de a proveni din distribuții complet diferite (ex: X normal, Y uniform).
2. **Normal bivariat ($\rho$):** Variabilele X și Y sunt generate împreună folosind funcția `MASS::mvrnorm()`, ceea ce garantează o corelație predefinită ($\rho$) între ele.

**[INSERT SCREENSHOT HERE: Apasă pe "Bidimensional" sus, alege modul "Independente" și fă screenshot panoului din stânga]**
**[INSERT SCREENSHOT HERE: Alege modul "Normal bivariat", setează rho la 0.5 și fă alt screenshot panoului din stânga]**

---

## Page 13: Bidimensional transformations

**13. Transformările Bidimensionale**

Pe baza variabilelor X și Y, se generează variabila rezultantă $Z = h(X, Y)$. Opțiunile de transformare bidimensională studiate sunt:
- $Z = X + Y$ (Suma variabilelor)
- $Z = X - Y$ (Diferența variabilelor)
- $Z = X * Y$ (Produsul variabilelor)
- $Z = \sqrt{X^2 + Y^2}$ (Distanța Euclidiană față de origine)

**[INSERT SCREENSHOT HERE: Fă screenshot selectorului "Transformarea h(X, Y)" din panoul din stânga]**

---

## Page 14: Scatterplot and histograms

**14. Corelația și Distribuțiile Rezultante**

Un instrument vizual cheie în analiza bidimensională este scatterplot-ul (graficul de dispersie). Acesta afișează fiecare pereche $(X, Y)$ sub forma unui punct, peste care este adăugată dreapta de regresie liniară pentru a ilustra direcția corelației. În plus, aplicația generează histograme individuale pentru X, Y și Z, grupate vizual.

**[INSERT SCREENSHOT HERE: Deschide tab-ul "Scatter (X, Y)" și fă screenshot graficului de dispersie cu puncte]**
**[INSERT SCREENSHOT HERE: Deschide tab-ul "Histograme X, Y, Z" și fă screenshot celor trei grafice]**

---

## Page 15: Bidimensional statistics

**15. Statisticile Bidimensionale**

Tab-ul de statistici calculează și rezumă toți indicatorii numerici. Se afișează mediile, variantele și cuartilele pentru fiecare din cele trei variabile (X, Y și Z). Sub acest tabel principal, aplicația calculează automat Covarianța teoretică și Corelația empirică.

**[INSERT SCREENSHOT HERE: Deschide tab-ul "Statistici" (în secțiunea bidimensională) și fă screenshot tabelelor afișate]**

---

## Page 16: Rho comparison requirement

**16. Analiza vizuală a Corelației ($\rho$)**

*Note for student: Modifică setările în meniul din stânga, fă un screenshot doar la graficul de dispersie (Scatter) pentru fiecare valoare, apoi pune-le în Word. Dedesubt, adaugă textul următor.*

Pentru a ilustra impactul corelației dintre două variabile normale, am generat trei instanțe ale Scatterplot-ului folosind valori diferite pentru $\rho$:

**[INSERT SCREENSHOT HERE: Setează rho = 0, fă screenshot la Scatterplot și pune-l aici]**
Pentru $\rho = 0$, norul de puncte nu are o structură liniară, sugerând lipsa corelației (variabile independente).

**[INSERT SCREENSHOT HERE: Setează rho = 0.5, fă screenshot la Scatterplot și pune-l aici]**
Pentru $\rho = 0.5$, se observă un trend clar ascendent: valorile mari ale lui X sunt asociate cu valori mari ale lui Y.

**[INSERT SCREENSHOT HERE: Setează rho = -0.5, fă screenshot la Scatterplot și pune-l aici]**
Pentru $\rho = -0.5$, relația devine invers proporțională, generând un trend descendent: pe măsură ce X crește, Y tinde să scadă.

---

## Page 17: Example scenarios for documentation

**17. Scenarii de Simulare**

*Note for student: Setează aplicația conform instrucțiunilor, obține graficele vizate și pune-le în locul cerut.*

**Scenariul 1: Distribuția Normală și Pătratul Ei**
Setări: Unidimensional -> Normal, $\mu = 0$, $\sigma = 1$, $n = 1000$, transformarea $g(x) = x^2$.
Observație: Variabila de bază X prezintă forma clasică de clopot, simetrică în jurul valorii 0. În momentul ridicării la pătrat, $Y = X^2$ se transformă într-o distribuție strict pozitivă, cu o asimetrie puternică spre dreapta (distribuție Chi-Pătrat).
**[INSERT SCREENSHOT HERE: Fă screenshot tab-ului "Comparație X vs Y" din acest scenariu]**

**Scenariul 2: Distribuția Uniformă și Logaritmul**
Setări: Unidimensional -> Uniform, $a = 0$, $b = 10$, $n = 1000$, transformarea $g(x) = log(x)$.
Observație: X este relativ plat (fiecare număr între 0 și 10 are o șansă similară de apariție). Aplicarea logaritmului transformă această bandă dreaptă într-o curbă concavă (asimetrică stânga), iar valorile $X = 0$ sunt aruncate din calcul automat de către sistem.
**[INSERT SCREENSHOT HERE: Fă screenshot tab-ului "Comparație X vs Y" din acest scenariu]**

**Scenariul 3: Suma variabilelor Normal Bivariate**
Setări: Bidimensional -> Normal bivariat, $\mu_X = 0$, $\mu_Y = 0$, $\sigma_X = 1$, $\sigma_Y = 1$, $\rho = 0.5$, $h(X, Y) = X + Y$.
Observație: Graficul de dispersie confirmă înclinația pozitivă ($\rho = 0.5$). Varianța variabilei rezultante Z nu este simpla adunare a variantelor individuale, ci include și covarianța pozitivă, ceea ce generează o dispersie mult mai mare a valorilor lui Z pe histogramă.
**[INSERT SCREENSHOT HERE: Fă screenshot tab-ului "Histograme X, Y, Z" din acest scenariu]**

---

## Page 19: Missing or weak parts to fix before final submission
*Note for student: Acesta este o notă doar pentru tine, nu include asta în raportul final. Proiectul prezintă următoarele lipsuri tehnice în codul actual:*
- Evaluarea vizuală pentru $\rho \in \{0, 0.5, -0.5\}$ nu are un ecran dedicat în cod (trebuie să generezi manual capturile de ecran pe rând, cum am sugerat mai sus).
- Secțiunea bidimensională nu conține interpretări textuale automate (ca la secțiunea unidimensională).
- Graficele sunt statice, nu există elemente interactive gen hover peste histograme (de ex. pachetul plotly lipsește).

---

## Page 20: Final Conclusion

**18. Concluzii**

Aplicația Shiny dezvoltată îndeplinește cu succes obiectivele problemei 2. Aceasta permite vizualizarea interactivă a conceptelor de probabilitate, demonstrând într-un mod dinamic faptul că transformările matematice pot modifica drastic forma și parametrii unei distribuții. Corelația a fost evidențiată ca un factor esențial care influențează direct varianța și structura variabilelor aleatoare compuse. Prin implementarea acestui proiect, a fost creat un mediu eficient pentru studiul practic al teoriei probabilităților.
