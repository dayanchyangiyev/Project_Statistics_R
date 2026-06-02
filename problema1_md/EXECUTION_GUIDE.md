# Execution Guide: How to Run the R Simulation

This guide provides step-by-step instructions on how to set up your environment, run the code, and retrieve the results for Problem 1.

---

## 1. Prerequisites
Before running the code, ensure you have the following installed:
- **R**: The core programming language. [Download R](https://cloud.r-project.org/)
- **RStudio (Optional but Recommended)**: A professional interface for writing and running R code. [Download RStudio](https://posit.co/download/rstudio-desktop/)

---

## 2. Setting Up the Workspace
1.  **Create a Project Folder:** Create a folder on your computer (e.g., `Project_Statistics_R`).
2.  **Move the Script:** Place the `problem1_simulation.R` file into this folder.
3.  **Open RStudio:**
    - Open RStudio.
    - Go to `File > Open File...` and select `problem1_simulation.R`.
    - Set the working directory: Go to `Session > Set Working Directory > To Source File Location`.

---

## 3. Running the Simulation
There are two ways to run the code:

### Option A: Run Everything (Recommended)
- Click the **Source** button (top right of the script editor) OR press `Ctrl+Shift+S` (Windows) / `Cmd+Shift+S` (Mac).
- The script will automatically check for missing packages (`tidyverse`, `lubridate`, `ggplot2`, `patchwork`) and install them.

### Option B: Run Line-by-Line
- Highlight the code you want to run and press `Ctrl+Enter` (Windows) / `Cmd+Enter` (Mac).
- **Caution:** This is slower as the simulation involves 1,000 repetitions and may take a few minutes.

---

## 4. What Happens During Execution?
As the code runs, watch the **Console** (bottom left). You will see progress messages like:
- `Simulare: p=0.001, strategie=random_fixed`
- `Simulare: p=0.005, strategie=adaptive`
- ... and so on.

**Note:** The Monte Carlo repetitions (1,000 per strategy) are computationally intensive. Depending on your computer speed, this may take **2 to 5 minutes**. Do not close R until you see the message:
`Simulare finalizată cu succes. Rezultatele au fost salvate în folderul: outputs_problem1`

---

## 5. Locating and Verifying Outputs
Once the code finishes, a new folder named `outputs_problem1` will appear in your project directory. 

### A. Check the CSV Files (Data)
Open these to get the numbers for your report:
1.  `strategy_summary.csv`: This is your **most important file**. It contains the average results for every strategy.
2.  `repeated_simulation_summary.csv`: Contains the results of every single one of the 1,000 runs (large file).
3.  `yearly_simulation_example.csv`: A sample of 365 days of data for one specific scenario.
4.  `checking_percentage_study.csv`: Data showing how detection probability grows from 1% to 30% check rates.

### B. Check the PNG Files (Images)
These are the plots you will insert into your documentation:
- `daily_evolution.png`: Shows traffic vs. detection.
- `strategy_comparison.png`: Comparison bars for detection probability.
- `cost_comparison.png`: Comparison bars for economic impact.
- `prob_vs_percent.png`: The safety curve.
- `dashboard_summary.png`: A combined view of multiple plots.

---

## 6. Troubleshooting
- **Error: "could not find function..."**: This means a library didn't load. Try running `library(tidyverse)` manually.
- **Script is "Frozen"**: It's likely just working on the 1,000 repetitions. Check the "Stop" sign (red hexagon) in the top right of the Console. If it's there, the code is still running.
- **Plots are missing**: Ensure you have permission to write to the folder. Try running RStudio as an Administrator.

---

## 7. Next Steps
After successfully running the code:
1.  Open `strategy_summary.csv`.
2.  Open `DOCUMENTATION_TEMPLATE_GUIDE.md`.
3.  Start copying the data and images into your final report as instructed in the template guide.
