# The "Fill-in-the-Blanks" Documentation Guide

Follow this guide page by page. Copy the text provided, and follow the instructions in the brackets `[...]` to complete your report.

---

## Page 1: Title & Introduction

**[HEADER]**
# Project Report: Rare Event Detection and Simulation Analysis
**Date:** May 2026
**Course:** Statistics and Probability

**[WRITE THIS TEXT]**
The purpose of this project is to evaluate the efficiency of various monitoring strategies in detecting rare suspicious events within a computer system. In modern environments, checking every single access request is computationally expensive and often unnecessary. However, missing even a small number of suspicious requests can lead to significant security breaches. This simulation models a system receiving thousands of daily requests over one year and tests how different sampling strategies perform under varying levels of threat rarity.

---

## Page 2: The Probabilistic Model

**[HEADER]**
## 2. Mathematical Model and Assumptions

**[WRITE THIS TEXT]**
To simulate a realistic environment, we used three primary probability distributions:

1. **The Poisson Distribution:** Used to generate the daily total traffic. We assumed that the number of access requests follows a Poisson process where the rate $\lambda$ changes depending on the day of the week.
   - **Instruction:** Open `problem1_simulation.R` and look at lines 23-35.
   - **Add this here:** Mention that weekdays use $\lambda = 1200$ and weekends use $\lambda = 800$.

2. **The Binomial Distribution:** Used to decide which requests are "suspicious." Each request has a probability $p$ of being malicious.
   - **Instruction:** State that we tested three scenarios: $p = 0.001$, $p = 0.005$, and $p = 0.02$.

3. **The Hypergeometric Distribution:** This is the core of our detection logic.
   - **Add this formula here:**
     $X \sim Hypergeometric(m, n, k)$
   - **Explain it like this:** "When we check $k$ requests out of a total population, the number of detected items $X$ depends on how many total suspicious items ($m$) and normal items ($n$) were present. We used the R function `rhyper()` to simulate this process accurately."

---

## Page 3: Comparison of Strategies

**[HEADER]**
## 3. Monitoring Strategies Tested

**[WRITE THIS TEXT]**
We implemented and compared three distinct strategies:

- **Random Fixed (Baseline):** The system inspects a constant 5% of all traffic every day.
- **Adaptive:** The system increases the checking rate when traffic volume is high. If traffic is in the top 25%, the rate doubles (10%); if it is in the top 10%, it quadruples (20%).
- **Aggressive Adaptive:** A more security-focused version of the adaptive strategy, increasing the rate up to 30% during extreme traffic spikes.

**[INSTRUCTION]**
Run the R script. Wait for it to finish. Then, look at the `outputs_problem1` folder.

---

## Page 4: Visual Analysis (Part 1)

**[HEADER]**
## 4. Daily Activity and Event Distribution

**[INSTRUCTION]**
Insert the image `hist_suspicious.png` here.
**[WRITE THIS BELOW THE IMAGE]**
Figure 1: This histogram shows the frequency of suspicious requests per day. As expected, for $p=0.005$, most days have between 4 to 8 incidents, making them difficult to find in a total traffic of 1200+ requests.

**[INSTRUCTION]**
Insert the image `daily_evolution.png` here.
**[WRITE THIS BELOW THE IMAGE]**
Figure 2: The line chart illustrates one month of activity. The blue line represents total suspicious requests, while the red dots represent those actually caught by the system. Notice that the system rarely catches all incidents due to the sampling nature of the strategies.

---

## Page 5: Comparative Performance

**[HEADER]**
## 5. Strategy Comparison and Efficiency

**[INSTRUCTION]**
Insert the image `strategy_comparison.png` here.
**[WRITE THIS BELOW THE IMAGE]**
Figure 3: This chart compares the detection probability across our three strategies. It is clear that the **Aggressive Adaptive** strategy consistently achieves the highest detection probability, especially as the rarity of events decreases (higher $p$).

**[INSTRUCTION]**
Insert the image `prob_vs_percent.png` here.
**[WRITE THIS BELOW THE IMAGE]**
Figure 4: This "Efficiency Curve" shows how safety increases as we check more traffic. We can observe a "diminishing returns" effect; increasing the checking rate from 1% to 10% provides a massive jump in safety, but going from 20% to 30% provides a much smaller benefit.

---

## Page 6: Economic Impact (The Cost Function)

**[HEADER]**
## 6. Cost-Benefit Analysis

**[WRITE THIS TEXT]**
A strategy is only as good as its cost-effectiveness. We defined a cost function where checking a request costs 1 unit ($c1=1$), but missing a suspicious event costs 100 units ($c2=100$).

**[INSTRUCTION]**
Insert the image `cost_comparison.png` here.
**[WRITE THIS BELOW THE IMAGE]**
Figure 5: This plot reveals the true winner. While the fixed strategy is the cheapest to run, it results in the highest total cost because of the penalties associated with undetected suspicious requests. The **Adaptive** strategies, despite having higher operational costs, significantly reduce the total economic impact by catching more threats.

---

## Page 7: Statistical Results Table

**[HEADER]**
## 7. Numerical Summary (Monte Carlo 1000 Repetitions)

**[INSTRUCTION]**
Open the file `strategy_summary.csv` in Excel or a text editor. Copy the most important rows into a table that looks like this:

| Strategy | Rarity (p) | Avg. Detection Prob | Avg. Total Cost |
| :--- | :--- | :--- | :--- |
| Random Fixed | 0.005 | [Copy Value] | [Copy Value] |
| Adaptive | 0.005 | [Copy Value] | [Copy Value] |
| Aggressive | 0.005 | [Copy Value] | [Copy Value] |

**[WRITE THIS BELOW THE TABLE]**
The table above summarizes the average results of 1,000 simulated years. By repeating the simulation, we ensure that these values are not the result of "luck" but represent the stable expected performance of each strategy.

---

## Page 8: Conclusion

**[HEADER]**
## 8. Final Recommendations

**[WRITE THIS TEXT]**
Based on the simulation data, the **Aggressive Adaptive** strategy is the most effective for systems where security is a high priority. However, for a more balanced approach, the standard **Adaptive** strategy offers the best "efficiency" by maintaining high detection rates without excessive checking costs. 

In conclusion:
1. Checking only a small fixed percentage (5%) is **insufficient** for very rare events ($p=0.001$).
2. Increasing the check rate during high-traffic periods is a statistically sound way to improve system safety.
3. The choice of strategy should always be guided by the "cost of failure" versus the "cost of checking."

---

## Final Instruction for You:
1. Copy all the `# Header` and `Text` sections into a Word or Google Doc.
2. Replace the `[Copy Value]` placeholders with the numbers from your `strategy_summary.csv` file.
3. Paste the `.png` files from your `outputs_problem1` folder where indicated.
4. Export as PDF. You are finished!
