# Problem 1 Walkthrough: Rare Events Detection and Simulation

This guide is designed to help you understand how the Problem 1 simulation works. Use this to grasp the logic behind the code so you can write your own official documentation.

---

## 1. What this project is about
Imagine a website or a server that gets thousands of visits every day. 
- **The Reality:** Most visitors are normal users, but a few are hackers or "suspicious" users.
- **The Problem:** You can't check everyone because it's too slow and expensive.
- **The Goal:** We want to test different "security guard" strategies to see which one catches the most bad guys without costing too much.

**Note:** This is a *simulation study*. We are creating a "fake" world with math to see how different rules would perform before applying them to a real system.

---

## 2. What the simulation generates
Every time the code runs for "one year," it creates a calendar where every day has these values:

| Variable | What it represents |
| :--- | :--- |
| **Total Requests** | Total number of people who visited the site that day. |
| **Normal Requests** | Safe, legitimate users. |
| **Suspicious Requests** | The "rare events" we want to catch. |
| **Checked Requests** | How many users the system actually inspected. |
| **Detected** | Suspicious users we successfully caught. |
| **Undetected** | Suspicious users who slipped through the system. |

---

## 3. Main assumptions used in the model
To make the simulation work, we made these "simplified" rules:
1.  **Count Data:** Traffic is made of whole numbers (you can't have 0.5 visits), so we use a model for counts.
2.  **Traffic Patterns:** Weekdays are busier than weekends. Sometimes, there are "spikes" (like a viral post).
3.  **Random Mixing:** Suspicious users don't announce themselves; they are mixed randomly among normal users.
4.  **Random Checking:** When the system checks a percentage of users, it picks them purely at random.

---

## 4. Why the Poisson distribution was used
We use the **Poisson distribution** because it is the "gold standard" for counting how many times something happens in a fixed time (like one day).

> **Drafting Tip (Reusable Block):** 
> "The total daily access requests were modeled using a Poisson distribution, as it is appropriate for independent count data occurring within a fixed time interval. We adjusted the mean ($\lambda$) to reflect higher traffic on weekdays and lower traffic on weekends, including a stochastic factor to simulate occasional high-traffic surges."

---

## 5. Suspicious request probabilities
We test three scenarios for how "rare" the bad events are:
- **p = 0.001 (0.1%):** Very rare. Only 1 in 1000 users is suspicious.
- **p = 0.005 (0.5%):** Rare. 5 in 1000 users.
- **p = 0.02 (2.0%):** Low frequency. 20 in 1000 users.

These are "rare" because if you only check 5% of users, the chance of your 5% sample hitting that specific 0.1% of users is quite low!

---

## 6. Checking strategies
The code compares three ways the "security guard" can work:

### random_fixed
- **Rule:** Check exactly 5% of everyone, every day.
- **Pros:** Very predictable and cheap.

### adaptive
- **Rule:** Be more alert when the site is busy.
- Normal days: 5% check.
- Busy days (Top 25%): 10% check.
- Extremely busy (Top 10%): 20% check.

### aggressive_adaptive
- **Rule:** Go into "high alert" mode during traffic spikes.
- Normal days: 5% check.
- Busy days: 15% check.
- Extremely busy: 30% check.

**Why adapt?** Often, hackers try to hide their activity during high-traffic events, or high traffic itself is a sign of an attack.

---

## 7. How detection is simulated
To decide if we "caught" a suspicious person, we use the **Hypergeometric Distribution**. 

In the code: `rhyper(1, m = s, n = total - s, k = checked)`
- **m:** Total suspicious people present.
- **n:** Total normal people present.
- **k:** How many people we grabbed to check.
- **Result:** How many "m" types we found in our "k" sample.

**Why not just multiply?** If you have 1 suspicious person and check 10% of traffic, you don't catch 0.1 persons. You either catch them (1) or you don't (0). The hypergeometric distribution handles this "all or nothing" logic correctly.

---

## 8. Metrics calculated
| Metric | Simple Explanation |
| :--- | :--- |
| **Detection Prob.** | "Did we catch *at least one* bad guy today?" |
| **Avg. Prop. Detected** | On average, what % of the bad guys do we catch? (Recall) |
| **Avg. Checks** | How much work did the system do? |
| **Efficiency** | `Bad Guys Caught / Total Checks`. Higher is better! |
| **Avg. Cost** | The total financial impact of the strategy. |

---

## 9. Cost function
We use a formula to see if a strategy is "worth it":
**Cost = (1 × Checks) + (100 × Missed Suspicious Events)**

- **Meaning:** It costs $1 to check a user, but it costs $100 in damages if a suspicious user gets through.
- **The Goal:** Find the "Sweet Spot" where you check enough to avoid the $100 penalties, but not so many that the $1 costs become too high.

---

## 10. Why the simulation is repeated 1000 times
If you simulate just one year, you might get a "lucky" or "unlucky" year. 
- By repeating it **1000 times** (Monte Carlo), we see the "average" outcome.
- **Mean:** The most likely result.
- **Standard Deviation:** How much the result "wiggles" or changes due to luck.

---

## 11. Study of increasing checking percentages
The code runs a separate test (1%, 5%, 10%, 20%, 30%).
- **The Question:** Does doubling my effort (from 5% to 10%) double my safety? 
- **The Answer:** Usually, you hit a point of "diminishing returns" where checking more doesn't help much more.

---

## 12. Plots generated by the code
1.  **Histogram of Suspicious Requests:** Shows how many "bad events" usually happen in a day.
2.  **Histogram of Detected:** Shows how many we actually catch.
3.  **Comparative Bar Chart:** Compare Strategies side-by-side. Look for which bar is highest for "Detection" and lowest for "Cost".
4.  **Daily Evolution:** A line graph. If the "Detected" dots follow the "Suspicious" line closely, the system is working well.
5.  **Prob vs. Percent:** A curve. Look for the "elbow" where the curve flattens out.

---

## 13. CSV files generated
- `yearly_simulation_example.csv`: A log of one fake year. Good for showing "raw data" examples.
- `strategy_summary.csv`: The final averages for each strategy. **Use this for your main tables!**
- `checking_percentage_study.csv`: Data for the 1% to 30% safety curve.

---

## 14. How to interpret the final results
- **Case A:** If `aggressive_adaptive` has the highest detection but the highest cost, it might be "too expensive" for a small company.
- **Case B:** If `adaptive` has almost the same detection as `aggressive` but costs much less, it is the **Winner**.
- **Check the numbers:** `[Insert detection probability from strategy_summary.csv here]` to prove your point.

---

## 15. Theoretical vs. Simulation Probability
- **Theoretical:** A perfect math formula (like $P = 1 - (1-p)^k$).
- **Simulation:** What actually happens when we "roll the dice" 1000 times.
- They should be close, but simulation is more "realistic" because it accounts for daily fluctuations.

---

## 16. Suggested structure for your final report
1.  **Problem Description:** What are rare events and why do we care?
2.  **Probabilistic Model:** Explain the Poisson and Binomial choices.
3.  **Checking Strategies:** Describe the three strategies we tested.
4.  **Results & Plots:** Show the bar charts and histograms.
5.  **Conclusion:** Which strategy do you recommend and why?

---

## 17. Short reusable text blocks

> **Model Choice:** "We utilized a Poisson distribution for daily traffic volume and a Binomial distribution for incident occurrence. This approach allows for a realistic representation of count-based system events."
>
> **Cost Function:** "The cost model weights the operational expense of checking (c1=1) against the high risk of undetected threats (c2=100), emphasizing the priority of security over minor resource savings."
>
> **Practical Conclusion:** "Based on the simulation results, the [Strategy Name] strategy provided the most balanced performance, achieving a high detection rate of [X%] while maintaining manageable costs."

---

## 18. Limitations
- We assume hackers are random. In real life, they are smart and might attack when they know you aren't looking.
- We chose the costs (1 and 100). If the cost of a leak is $10,000, the "best" strategy would change!

---

## 19. Checklist before submitting
- [ ] Does the R script create the `outputs_problem1` folder?
- [ ] Are there 1000 repetitions?
- [ ] Did you explain the Hypergeometric distribution?
- [ ] Is the "Best Strategy" clearly named in your conclusion?
