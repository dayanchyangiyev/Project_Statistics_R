# The "Fill-in-the-Blanks" Documentation Guide (Problem 2)

Follow this guide page by page. Copy the text provided, and follow the instructions in the brackets `[...]` to complete your report.

---

## Page 1: Title & Introduction

**[HEADER]**
# Project Report: Shiny Application for Transformations of Continuous Random Variables
**Date:** May 2026
**Course:** Statistics and Probability
**Team Members:** [Your Names Here]

**[WRITE THIS TEXT]**
The purpose of this project is to construct and evaluate an interactive Shiny application designed to simulate and study continuous random variables. In probability theory, understanding how mathematical transformations affect the distribution of a random variable is crucial. This project bridges the gap between theoretical probability and practical data science by providing a dynamic environment where users can generate random samples, apply transformations, and instantly observe the statistical consequences.

The application is meticulously divided into two primary analytical sections:
1. **The One-Dimensional Case:** This section focuses on generating a single random variable $X$ from a selection of known continuous distributions (Normal, Exponential, Uniform, and Gamma). It then applies a specific mathematical transformation $Y = g(X)$—such as squaring the variable, taking its absolute value, applying the natural logarithm, or utilizing the sigmoid function. The system then compares the original distribution of $X$ with the new distribution of $Y$ both visually (using overlapping density curves and histograms) and statistically (using descriptive tables).
2. **The Bidimensional Case:** This more advanced section handles two random variables, $X$ and $Y$. It allows the user to define whether these variables are independent or correlated (using a bivariate normal distribution with a specific correlation coefficient $\rho$). The application then constructs a third combined variable $Z = h(X, Y)$ using operations like addition, subtraction, multiplication, or Euclidean distance. It provides a comprehensive analysis of the resulting distributions, their covariance, and their correlation.

---

## Page 2: Application Overview and Architecture

**[HEADER]**
## 2. Application Interface and Usage

**[INSTRUCTION]**
Run the Shiny app `problema2_app.R`. Once it opens, take a screenshot of the main "Unidimensional" tab showing the entire screen (the sidebar on the left and the "Distribuția lui X" plot on the right). Insert the screenshot here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 1: The main graphical user interface of the Shiny application. The application utilizes the `bslib` package with the "flatly" theme to provide a clean, modern aesthetic. The layout is structured with a fixed sidebar on the left for configuration and a large main panel on the right with tabbed navigation for output display. 

The configuration sidebar acts as the control center of the simulation. Here, the user can select the theoretical base distribution and finely tune its mathematical parameters (for instance, setting $\mu$ and $\sigma$ for the Normal distribution or the bounds $a$ and $b$ for the Uniform distribution). Furthermore, the user can determine the sample size ($n$), which directly impacts the smoothness and accuracy of the empirical histograms, and finally, select the transformation function to be applied.

---

## Page 3: Theoretical Background and Base Distributions

**[HEADER]**
## 3. Base Probability Distributions

**[WRITE THIS TEXT]**
To ensure the application covers a wide array of probabilistic behaviors, it supports the generation of random samples from four fundamental continuous distributions. Each distribution serves a unique purpose in modeling real-world phenomena:
- **Normal Distribution:** Represented by the classic bell curve, parameterized by its mean ($\mu$) and standard deviation ($\sigma$). This is the most common distribution in statistics due to the Central Limit Theorem.
- **Exponential Distribution:** Characterized by its rate parameter ($\lambda$), this distribution is heavily right-skewed and is traditionally used to model the time between independent events.
- **Uniform Distribution:** Defined by a minimum bound ($a$) and a maximum bound ($b$), representing a scenario where all outcomes in a continuous interval are equally likely.
- **Gamma Distribution:** A versatile distribution defined by a shape parameter ($\alpha$) and a scale parameter ($\theta$), often used for modeling continuous variables that are always positive and possess skewed distributions.

The accuracy of the simulation is verified by overlaying the theoretical probability density function (PDF) onto the empirical histogram of the generated sample.

**[INSTRUCTION]**
In the app, set the distribution to "Gamma", set $\alpha = 2$ and $\theta = 2$, with $n = 5000$. Take a screenshot of the "Distribuția lui X" tab showing the histogram and the red density curve. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 2: Empirical histogram of the Gamma distribution overlaid with the theoretical density curve (in red). The close match between the bars and the line confirms that the `rgamma()` function is correctly generating the required distribution.

---

## Page 4: One-Dimensional Transformations ($Y = g(X)$)

**[HEADER]**
## 4. Applying Mathematical Transformations: $Y = g(X)$

**[WRITE THIS TEXT]**
The core functionality of the one-dimensional module is applying a mathematical transformation $g(x)$ to the initial random variable $X$. The application supports five distinct transformations:
1. $Y = X^2$: Squares the values, making all outputs strictly positive and heavily skewing the data to the right.
2. $Y = |X|$: The absolute value transformation, folding negative values over the y-axis.
3. $Y = \log(X)$: The natural logarithm. Because the logarithm is undefined for values less than or equal to zero, the application automatically filters out invalid inputs.
4. $Y = \exp(X)$: The exponential function, which drastically stretches the right tail of the distribution.
5. $Y = 1 / (1 + \exp(-X))$: The sigmoid function, highly utilized in machine learning, which elegantly compresses any continuous variable into a strict $(0, 1)$ interval.

**[INSTRUCTION]**
Set the app to Normal distribution ($\mu=0, \sigma=1$), $n=2000$, and $g(x) = x^2$. Go to the "Distribuția lui Y = g(X)" tab. Take a screenshot showing the histogram, the descriptive statistics table, and the automatic interpretation text. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 3: The distribution of $Y = X^2$ derived from a standard normal distribution. The resulting variable $Y$ follows a Chi-squared distribution with 1 degree of freedom. The automatic interpretation module correctly notes that the transformation has produced strictly positive values and has significantly altered the symmetry of the original bell curve.

---

## Page 5: Visual Comparison of 1D Transformations

**[HEADER]**
## 5. Visual Comparison Framework

**[WRITE THIS TEXT]**
To provide immediate visual feedback on the effect of a transformation, the application leverages the `patchwork` package in R. This allows the user interface to align the distribution of $X$ and the distribution of $Y$ vertically on the same screen. By observing the two plots side-by-side, the user can visually trace how the transformation $g(x)$ stretches, compresses, or shifts the domain of the probability density.

**[INSTRUCTION]**
Set the app to Uniform distribution ($a=0, b=10$), $n=1000$, and $g(x) = \log(x)$. Go to the "Comparație X vs Y" tab and take a screenshot of the stacked plots. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 4: A comparative view using the `patchwork` package. The top graph shows the flat, uniform distribution of $X \sim U(0,10)$. The bottom graph shows $Y = \log(X)$, which is heavily left-skewed. This demonstrates how a uniform input can be warped into a distribution with a long tail simply by applying a logarithmic transformation.

---

## Page 6: Bidimensional Simulation Framework

**[HEADER]**
## 6. Bidimensional Case: Generating $X$ and $Y$

**[WRITE THIS TEXT]**
The bidimensional section expands the scope of the project to investigate the combined behavior of two random variables, $X$ and $Y$. The application offers two sophisticated methods for generating these variables:
1. **Independent Generation:** The variables $X$ and $Y$ are generated entirely independently. The user has the freedom to select completely different probability distributions for each variable (for example, $X$ can be Normal while $Y$ is Exponential). Because they are independent, their theoretical covariance and correlation are exactly zero.
2. **Bivariate Normal Generation:** In scenarios where variables influence one another, the application utilizes the `mvrnorm()` function from the `MASS` package to generate $X$ and $Y$ simultaneously from a Bivariate Normal Distribution. This mode allows the user to explicitly define the correlation coefficient ($\rho$), forcing the two variables to be linearly dependent.

**[INSTRUCTION]**
Switch to the "Bidimensional" tab. Select the "Independente" mode. Set $X$ to Normal and $Y$ to Uniform. Take a screenshot of the configuration sidebar. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 5: Configuration panel for the independent generation mode, allowing the user to mix and match different theoretical distributions to see how they combine.

---

## Page 7: Combining Variables ($Z = h(X,Y)$)

**[HEADER]**
## 7. Analyzing the Combined Variable $Z = h(X, Y)$

**[WRITE THIS TEXT]**
Once the variables $X$ and $Y$ are generated, the application calculates a third variable $Z$ based on a user-selected function $h(X,Y)$. The available operations represent common scenarios in statistical modeling:
- $Z = X + Y$: The sum of the variables, useful for studying convolutions.
- $Z = X - Y$: The difference between the variables.
- $Z = X \cdot Y$: The product of the variables.
- $Z = \sqrt{X^2 + Y^2}$: The Euclidean distance from the origin to the point $(X, Y)$.

The application calculates descriptive statistics (mean, variance, standard deviation, and quartiles) for $X$, $Y$, and $Z$ side-by-side, allowing for a rigorous comparison of how the variance and mean behave when two random variables interact.

**[INSTRUCTION]**
In the Bidimensional tab, select "Normal bivariat ($\rho$)", set $\rho = 0.5$, and choose the transformation $Z = X + Y$. Go to the "Statistici" tab and take a screenshot of the descriptive statistics tables showing the Covariance and Correlation. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 6: Descriptive statistics for the bidimensional simulation. Because the variables are positively correlated ($\rho = 0.5$), the empirical correlation closely matches this target. Furthermore, the variance of $Z$ is substantially larger than the sum of the variances of $X$ and $Y$, perfectly illustrating the theoretical formula: $Var(X + Y) = Var(X) + Var(Y) + 2Cov(X, Y)$.

---

## Page 8: Visualizing Correlation ($\rho$)

**[HEADER]**
## 8. The Impact of Correlation on Scatterplots

**[WRITE THIS TEXT]**
Scatterplots are the most effective tool for visually assessing the relationship between two continuous variables. By plotting $X$ on the horizontal axis and $Y$ on the vertical axis, and overlaying a linear regression line, the application makes it immediately obvious whether the variables are independent, positively correlated, or negatively correlated. To thoroughly document this, we tested the Bivariate Normal generator across three distinct correlation coefficients.

**[INSTRUCTION]**
Set the app to "Normal bivariat" mode. Set $\rho = 0$. Go to the "Scatter (X, Y)" tab and take a screenshot. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 7 ($\rho = 0$): When the correlation coefficient is zero, the scatterplot resembles a circular, dispersed cloud of points. The regression line is nearly perfectly horizontal, indicating that knowing the value of $X$ provides absolutely no information about the value of $Y$.

**[INSTRUCTION]**
Change $\rho$ to $0.8$ (or $0.5$) and take another screenshot of the Scatter tab. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 8 ($\rho > 0$): With a strong positive correlation, the cloud of points stretches into an ellipse tilting upwards from left to right. The regression line has a steep positive slope, confirming that higher values of $X$ are strongly associated with higher values of $Y$.

**[INSTRUCTION]**
Change $\rho$ to $-0.8$ (or $-0.5$) and take a final screenshot of the Scatter tab. Insert it here.

**[WRITE THIS BELOW THE IMAGE]**
Figure 9 ($\rho < 0$): A negative correlation produces an ellipse tilting downwards. The steep negative slope of the regression line indicates an inverse relationship: as $X$ increases, $Y$ consistently decreases.

---

## Page 9: Input Validation and Application Robustness

**[HEADER]**
## 9. Input Validation and System Stability

**[WRITE THIS TEXT]**
A critical aspect of software engineering in data science is ensuring that mathematical operations do not crash the system when provided with edge cases or impossible parameters. This application implements a robust input validation layer using Shiny's `validate()` and `need()` functions. 

Before any random numbers are generated or any plots are drawn, the system checks a strict set of rules:
- The sample size $n$ is restricted to a minimum of 50 to prevent statistically meaningless histograms.
- Parameters that represent spread or rates, such as the standard deviation ($\sigma$) or the exponential rate ($\lambda$), are mathematically required to be strictly positive.
- For the Uniform distribution, the system verifies that the lower bound ($a$) is strictly less than the upper bound ($b$).
- For the Bivariate Normal distribution, the correlation coefficient ($\rho$) is rigidly confined to the valid interval of $(-1, 1)$.

If a user attempts to input an invalid value, the simulation is paused, and a clear, user-friendly message is displayed instead of a cryptic R execution error. Additionally, when applying transformations like $g(x) = \log(x)$, the `apply_transform()` function safely intercepts zero and negative numbers, replacing them with `NA` (Not Available). The application then counts these omitted values and reports them cleanly in the descriptive statistics table, ensuring total transparency.

---

## Page 10: Conclusion

**[HEADER]**
## 10. Conclusion and Final Thoughts

**[WRITE THIS TEXT]**
This Shiny application successfully fulfills the objectives of Problem 2 by providing a highly interactive, robust, and visually comprehensive tool for studying continuous random variables. 

Through the one-dimensional simulations, it becomes vividly clear that non-linear transformations can drastically alter the foundational characteristics of a probability distribution—shifting its domain, destroying its symmetry, and creating heavy tails. The automatic interpretation engine successfully flags these critical structural changes.

In the bidimensional simulations, the application effectively demonstrates the profound impact that covariance and correlation have on compound variables. By manipulating the $\rho$ slider, users can witness in real-time how correlation tightly binds variables together on a scatterplot and mathematically inflates or deflates the variance of their sum.

Ultimately, this project highlights the power of R and Shiny in making abstract probability concepts tangible. By combining mathematical rigor with dynamic visualizations, it serves as an excellent educational platform for both fundamental and advanced statistical analysis.

---

## Final Instruction for You:
1. Create a new Word document.
2. Copy all the `**[HEADER]**` titles and the `**[WRITE THIS TEXT]**` paragraphs exactly as they are written above.
3. Follow the `**[INSTRUCTION]**` blocks very carefully to generate the correct configurations in your Shiny app.
4. Take the screenshots and paste them directly below their corresponding text sections.
5. Export your finished Word document as a PDF!
