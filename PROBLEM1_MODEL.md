# Problem 1: Rare Event Detection and Simulation Study

## 1. Problem Description
The objective is to analyze the effectiveness of a monitoring system in detecting "rare events" (suspicious access requests) within a high-traffic environment. We simulate a computer system that receives a large volume of daily requests over one calendar year. While most traffic is legitimate, a very small, variable proportion consists of suspicious activities.

The system cannot check every single request due to resource constraints, so it employs various sampling strategies. The goal is to evaluate which strategy provides the best balance between detection probability, resource consumption, and operational cost.

---

## 2. The Simulation Model: Type and Framework
This is a **Stochastic Discrete-Event Simulation** using **Monte Carlo methods**.

*   **Stochastic:** The model relies on random variables and probability distributions to mimic real-world uncertainty (e.g., how many people visit a site, or whether an individual request is malicious).
*   **Monte Carlo:** We run the entire year-long scenario 1,000 times. By repeating the random experiment many times, we obtain stable average metrics (Expected Values) and understand the variance (Risk).

---

## 3. Step-by-Step Definitions

### A. Traffic Generation
The volume of requests is modeled using a **Poisson Distribution**. This is the standard choice for "counting" independent events occurring in a fixed interval.
*   **Seasonality:** The model distinguishes between weekdays (high traffic) and weekends (low traffic).
*   **Anomalies:** A "Spike" logic is included, where there is a 5% chance of an unexpected surge in traffic, simulating viral events or system stress.

### B. Incident Modeling
Suspicious requests are modeled using a **Binomial Distribution**.
*   Each incoming request is treated as a Bernoulli trial with a success probability `p` (where "success" is a suspicious event).
*   We test three levels of rarity: **0.1%**, **0.5%**, and **2%**.

### C. The Checking (Sampling) Mechanism
The system selects a subset of the total traffic to inspect. The number of checks is determined by three distinct strategies:
1.  **Fixed Random:** A constant 5% of daily traffic is checked.
2.  **Adaptive:** The system monitors total traffic. If traffic is higher than usual (top 25% or top 10% of days), it increases the checking rate (to 10% or 20%).
3.  **Aggressive Adaptive:** Similar to Adaptive, but with much steeper increases (up to 30% check rate) during high-traffic surges.

### D. The Detection Model (Capture-Recapture logic)
Once a sample of `k` requests is selected from a total of `N` requests (containing `S` suspicious ones), the number of *detected* incidents follows a **Hypergeometric Distribution**.
*   This distribution is used because the system samples "without replacement"—once a request is checked, it isn't put back to be checked again in the same sample.

---

## 4. The Solution Applied

### Step-by-Step Explanation of the Simulation Logic:
1.  **Environment Setup:** Define costs (cost per check vs. penalty for missed incidents) and rarity levels.
2.  **Daily Loop (365 days):**
    *   Determine the day type (weekend/weekday).
    *   Generate `Total Requests`.
    *   Generate `Suspicious Requests` based on the current rarity level `p`.
    *   Calculate the `Check Rate` based on the chosen strategy and the current traffic volume.
    *   **Simulate Detection:** Use the hypergeometric distribution to find how many of the `Suspicious Requests` fell into the `Checked Requests` sample.
    *   Calculate the **Daily Cost**: `Cost = (Checks * c1) + (Undetected * c2)`.
3.  **Aggregation:** Calculate yearly totals and averages (KPIs).
4.  **Monte Carlo Loop:** Repeat the entire year 1,000 times to calculate the Mean and Standard Deviation for all metrics.
5.  **Parametric Study:** Separately test how the detection probability grows as the fixed checking percentage increases from 1% to 30%.

---

## 5. Metrics & Indicators (KPIs)
*   **Detection Probability:** The likelihood of catching at least one suspicious request on a day when an incident occurs.
*   **Capture Rate (Recall):** The average percentage of suspicious requests successfully caught.
*   **Resource Efficiency:** Number of detected incidents per unit of checking effort.
*   **Total Economic Impact:** The sum of operational checking costs and the "damage" cost of undetected threats.

---

# [Deep Dive] The First-Principles of the Simulation: Why this World Works

### 1. Validate the Friction: Why this feels like "Magic Math"
Most people look at a simulation and see a black box that spits out numbers. They see "Poisson" or "Hypergeometric" and treat them like magic spells to be memorized. The friction you're feeling is natural: **how can a few formulas represent a complex computer system for a whole year?** The trap is thinking the math is the *solution*. It's not. The math is just a **language** describing a physical reality we've constructed. We aren't calculating a result; we are building a world and watching it run.

### 2. The Physical Translation: Switching Universes
To understand the solution, stop thinking about "code" and start thinking about **Physical Plumbing and Fishing Nets.**

*   **The Traffic (Poisson as a Water Pipe):** Imagine a water pipe. If 1,200 gallons flow through every hour, but each drop of water is independent, they don't arrive in a perfect, robotic line. They bunch up. Some seconds are dry; some are a flood. **The Poisson Distribution** is the math of "Bunching." It describes a pipe that has a constant pressure (the average $\lambda$) but where the individual drops (access requests) are chaotic. We switch to the "Poisson Universe" because it’s the only way to model a system that is busy on average but unpredictable in the moment.
*   **The Incident (Binomial as a Hidden Lottery):** Imagine every person entering the building is handed a ticket. 99.9% of tickets say "Guest." 0.1% say "Infiltrator." The **Binomial Universe** is simply a massive bag of these tickets. We don't know *who* has the bad ticket; we just know the "Pressure" of the lottery ($p$).
*   **The Detection (Hypergeometric as a Blind Fishing Net):** This is the key "World-Switch." You have a pond (the daily requests). Some fish are blue (normal), and 5 fish are red (suspicious). You throw a net that covers 5% of the pond. **How many red fish are in your net?** 
    - If you use a simple multiplier (5 fish $\times$ 5% = 0.25 fish), you are in a "continuous world" that doesn't exist. You can't catch a quarter of a fish.
    - The **Hypergeometric Universe** is the "Discrete World." It respects the fact that you either pulled the red fish out of the water or you didn't. It is the geometry of **sampling without replacement.**

### 3. The Engine Check: Looking Under the Hood
Let's look at the "Plumbing" of the R function:
`rhyper(nn = 1, m = suspicious, n = normal, k = checked)`

*   **`nn = 1`**: This is the "Time Trigger." We are asking the universe to happen **one time** (for this specific day).
*   **`m` (The Target Area)**: This is the physical count of "Red Fish" in the pond.
*   **`n` (The Void)**: This is the physical count of "Blue Fish" (everyone else).
*   **`k` (The Net Size)**: This is the size of our sample.
*   **The Result**: The number of Red Fish that *physically* ended up inside the boundary of our net `k`.

### 4. The Gauntlet: Your Mission Checklist
To truly "get" why the simulation works, you must be able to visualize the "Daily Machine" running in this order. If any step fails, the world breaks:

1.  **Pressure Check:** Did you set the pipe pressure ($\lambda$) correctly for a weekend? (Is the water flowing slower?)
2.  **The Lottery:** Based on that day's flow, how many "Infiltrator" tickets were actually handed out?
3.  **The Net Strategy:** Did the traffic trigger the "High Alert" mode? If so, did your net ($k$) grow from 5% to 20%?
4.  **The Catch:** Throw the net (Hypergeometric). Count the results.
5.  **The Bill:** Calculate the cost of the net you threw PLUS the cost of the red fish that stayed in the pond.

### 5. The Post-Mortem: Why Monte Carlo?
Most students ask: "If I have the formula, why run it 1,000 times?"
**The Intuition Realignment:** Imagine throwing that fishing net once. You might get lucky and catch all 5 red fish. You might get unlucky and catch 0. If you only look at one day (or one year), you are looking at **luck**, not **reality**.
By running it 1,000 times, we are watching 1,000 "Parallel Universes." When we average them, the "Luck" cancels out, and the **True Geometry** of the strategy emerges. If Strategy A is $10,000 cheaper across 1,000 universes, it is objectively the better engine.

**You have now leveled up.** You are no longer "running a script"; you are an architect of parallel worlds, testing the structural integrity of security nets against a chaotic tide of data.

