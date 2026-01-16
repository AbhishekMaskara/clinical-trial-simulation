# ONCO-2026 | Virtual Phase II Clinical Trial Simulation
## Overview

ONCO-2026 is a self-directed, AI-assisted learning project designed to explore how virtual clinical trials can be architected, simulated, and analyzed before real-world execution.
The project focuses on understanding the logic behind clinical trial design, biological assumptions, and regulatory-aligned data structures, rather than building a production-ready or validated system.

This repository documents the thinking and structure required to move from a clinical hypothesis → trial architecture → simulation-ready inputs → decision-relevant endpoints.

## The Why Behind the Data

Clinical trial datasets are often viewed as static tables, but in reality they are expressions of biological and clinical assumptions.
In ONCO-2026, every table, variable, and schedule exists to encode a specific hypothesis about disease progression, drug exposure, and resistance dynamics.

The goal of this project is to make that logic explicit and traceable.

## Target Population

Patients with unresectable or metastatic lung adenocarcinoma and number of patients = 250 

Presence of EGFR driver mutations

Population reflects a typical Phase II efficacy-seeking cohort in advanced NSCLC

## Mechanism of Action (Conceptual)

ABX-99 is a hypothetical EGFR-targeted tyrosine kinase inhibitor.

Binds to the ATP-binding pocket of the EGFR receptor

Inhibits downstream signaling pathways involved in tumor cell proliferation

Continuous exposure is assumed to apply sustained selective pressure on tumor clones

⚠️ Drug behavior and biology are simplified for learning purposes.

## Central Hypothesis

### Arm A (Continuous Exposure):
Sustained daily dosing may promote rapid emergence of secondary resistance mutations (e.g., T790M-like behavior), leading to earlier progression.

### Arm B (Pulsed High-Dose Exposure):
Intermittent high-dose exposure with longer rest periods may reduce selective pressure, clear sensitive tumor cell populations, and delay resistance emergence, thereby prolonging Progression-Free Survival (PFS).

This hypothesis is explored in silico through patient-level simulation rather than tested clinically.

## Study Design (Simulated)

### Protocol Title
A Phase II, Randomized, Open-Label Simulation of Dose-Dense vs. Pulsed High-Dose Chemotherapy in Advanced NSCLC

### Key Design Characteristics

Study Phase: Phase II (Efficacy & Safety Optimization)

Design Type: Parallel Group, Fixed-Schedule

Randomization: 1:1 (simulated)

### Treatment Arms

Arm A (Control):
10 mg daily × 21 days + 7 days rest
(28-day cycle)

Arm B (Experimental):
20 mg daily × 14 days + 14 days rest
(28-day cycle)

### Treatment Duration

Maximum of 6 cycles (~6 months)

Treatment continues until disease progression or unacceptable toxicity

## Project Scope

This repository focuses on:

Encoding trial architecture using CDISC Trial Design concepts (TE, TA, TV, TI)

Preparing simulation-ready representations of protocol logic using Stochastic Agent Based Simulation in Python

Exploring synthetic clinical data generation (in progress)

Deriving decision-relevant endpoints such as PFS through analysis workflows

## Important Disclaimer

This project is:

A learning and exploration framework

Not a real clinical trial

Not a validated pharmacological or regulatory model

Not intended for clinical, regulatory, or commercial use

All assumptions are simplified and explicitly documented to support learning in virtual clinical trials, digital twins, and model-informed development.

## Next Steps

Patient-level stochastic simulation of tumor dynamics and drug exposure

Time-to-event modeling and censoring logic

Sensitivity analysis across dosing strategies

Expanded documentation of modeling assumptions

## Final note

This repository reflects my transition from medical biotechnology toward simulation-driven clinical development, using AI-assisted tools to accelerate learning while maintaining independent reasoning about trial design, biology, and decision-making.
