# Why Raw Hospital Survival Rates Can Mislead Patients: A Data Look at Cardiac Catheterization

**By Aimee Dastin**

When a critically ill patient enters the intensive care unit, doctors often rely on invasive diagnostic tools to guide treatment. One such procedure is right heart catheterization (RHC), in which a thin tube is threaded into the pulmonary artery to directly measure heart function.

At first glance, hospital records seem to tell an alarming story about the procedure: patients who receive an RHC appear noticeably more likely to die within 30 days than those who do not.

But a closer statistical look at data from 5,735 critically ill hospitalized adults, originally collected in a landmark study by Connors et al. (1996), reveals a textbook trap in healthcare data: **confounding by indication**. In medicine, the patients who receive the most aggressive interventions are often the sickest to begin with.

---

### Sicker Patients, Skewed Numbers

To understand what the raw numbers were hiding, I compared baseline health indicators between the 2,184 patients who received an RHC within 24 hours of admission and the 3,551 patients who did not.

Before any statistical adjustment, the two groups were far from equal:

* **Lower baseline survival odds:** Patients selected for RHC had a lower estimated two-month survival probability upon admission (56.8%) compared to those who did not receive the procedure (60.7%).
* **Worse respiratory distress:** RHC patients entered with substantially worse arterial oxygenation, a mean PaO2/FiO2 ratio of 192.4, compared to 240.6 in the non-RHC group.
* **Higher acute inflammation:** RHC patients also showed higher average white blood cell counts (16.3 vs. 15.3) and higher rates of severe conditions like multiple organ system failure with sepsis.

![Baseline Arterial Oxygenation Comparison](chart1_baseline_oxygenation.png)

Comparing raw survival rates between these two groups isn't an apples-to-apples test of the procedure; it's comparing critically unstable patients against moderately more stable ones.

---

### Leveling the Playing Field

To isolate the effect of the procedure itself, I used **1:1 propensity score matching**, a statistical technique that pairs each RHC patient with a non-RHC patient who had a nearly identical baseline health profile across 18 clinical and demographic factors, including age, primary diagnosis, heart failure history, and vital signs.

Matching successfully balanced almost every baseline indicator between the 2,184 pairs. Once the two groups started on roughly equal footing, the apparent survival gap vanished: a logistic regression on the matched patients found **no statistically significant difference in 30-day mortality** between those who received the catheterization and those who did not ($p = 0.547$, odds ratio $\approx 1.04$).

![30-Day Mortality Rate Before and After Propensity Score Matching](chart2_mortality_comparison.png)  
**[Explore the interactive version of this chart on Datawrapper →](https://datawrapper.dwcdn.net/ILv9i/1/)**

---

### What This Data Can—and Cannot—Show

While matching eliminates much of the distortion in the raw numbers, observational hospital data has strict limits that journalists and patients must keep in mind:

1. **Residual clinical gaps remain:** Even after matching, RHC patients still had slightly worse baseline oxygenation levels (an average PaO2/FiO2 ratio of 208.1 vs. 192.4). Because respiratory failure is a major driver of ICU mortality, the treated group likely remained slightly sicker than their matched counterparts.
2. **Missing variables matter:** Secondary diagnoses had to be excluded from the model due to high rates of missing records, and the dataset lacks comprehensive ICU severity scores (such as APACHE III).

**The takeaway:** Observational medical data is powerful for spotting patterns, but raw outcome comparisons without clinical context can easily misrepresent whether a treatment helps or harms. Understanding *who* gets a procedure, and why, is essential before drawing conclusions from hospital statistics.

---

### Methodology & Reproducibility

* **Data Source:** Observational dataset of 5,735 hospitalized adult patients from Connors et al. (1996) (*JAMA*), restricted to 20 primary clinical covariates.
* **Tools & Methods:** Analysis conducted in R (`tidyverse`, `MatchIt`, `cobalt`). Propensity scores were estimated via logistic regression (`glm`) using 1:1 nearest-neighbor matching without replacement across 18 baseline covariates (`cat2` was excluded due to missingness). Post-matching treatment effect on 30-day mortality was estimated via binary logistic regression.
* **Source Code:** [View the full R script (`rhc_analysis.R`)](rhc_analysis.R)
