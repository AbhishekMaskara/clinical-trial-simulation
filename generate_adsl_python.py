#-----------------------------CDISC COMPLIANT CLINICAL TRIAL DATA----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
#--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_adsl_python.py
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-04
# PURPOSE           : Synthetic CDISC ADSL (Subject-Level) Dataset Generator.
#                       Includes Treatment Arm (ARM) and Actual Arm (ACTARM).
#                       Matches the R Lang logic for validation purposes.
# 
#  DERIVATION LOGIC :
#  1. USUBJID       : STUDYID + SITEID + SUBJID 
#  2. ARM           : Randomized 1:1 to "Molecule-X" or "Placebo".
#  3. ACTARM        : Set equal to ARM (Assumed 100% compliance).
#  4. OVAL          : Efficacy outcome (Responder/Non-responder).
#                      -[TARGET HIT] Molecule-X + Mutation  = 85% Response * THE 85% RESPONSE defines the ideal pateint as the key(Drug) and Lock(Mutation) both are present, cancer cells get killed. 
#                      -[TARGET MISS] Molecule-X + Wildtype  = 30% Response * The 30% Response defines the MISS of the treatment as Lock is missing and loss response is there as cells died because of Toxicity of the drug or targeting any weak pathway.
#                      -[BASELINE/NOISE] Placebo                = 10% Response * The 10% response defines very low response as the key is missing and the sugar pill is not an actual drug so response might be due to placebo effect or certain situation changes.
#-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# 1. SETTING UP THE REQUIRED PYTHON FILES 
import pandas as pd  # Python Data Analysis Library (DATA MANIPULATION)
import random

# 2. INITIALZING THE PROGRAMME
random.seed(42) # Ensuring the reproducibility of the result("THE GOD MODE")
study_id_const = "ONCO-2026"
site_id_const = "001"
n_subjects = 100

# 3. DATA CONTAINERS
studyid, siteid, subjid, usubjid = [],[],[],[]
age, sex, arm, actarm, gene, oval = [],[],[],[],[],[]

print("LOG: INITIATING THE CLINICAL SIMULATION")

# 4. GENERATION LOOP
for i in range(1,n_subjects):

    #---A. IDENTIFIERS (SDTM STANDARDS)--
    s_id = f"{100+1}" # local subject ID (e.g., 101)
    u_id = f"{study_id_const}-{site_id_const}-{s_id}" # Unique Subject ID

    studyid.append(study_id_const)
    siteid.append(site_id_const)
    subjid.append(s_id)
    usubjid.append(u_id)

    #----B. DEMOGRAPHICS---
    age.append(random.randint(30,80))
    sex.append(random.choice(["M","F"]))

    #----C. TREATMENT ARM & BIOMARKER ---
    # RANDOMIZE BIOMARKER: 15% BRCA1, 15% BRCA2, 70% WILDTYPE
    curr_gene = random.choices(["BRCA1","BRCA2","WILDTYPE"], weights=[15,15,70])[0]
    gene.append(curr_gene)

    # RANDOMIZE ARM: 50% DRUG, 50% PLACEBO
    curr_arm = random.choices(["Molecule-X","Placebo"], weights=[50,50])[0]
    arm.append(curr_arm)
    actarm.append(curr_arm)  # ACTARM = ARM (Assuming 100% compliance)

    # ---D. CLINICAL OUTCOME (The logic Core)---
    if curr_arm == "Placebo":
        # 10% RESPONSE , 90% NON-RESPONSE
        curr_oval = random.choices(["RESPONDER","NON-RESPONDER"], weights=[10,90])[0]
    elif curr_arm == "Molecule-X" and curr_gene != "WILDTYPE":
        # DRUG + MUTATION = 85% RESPONSE , 15% NON-RESPONSE
        curr_oval = random.choices(["RESPONDER","NON-RESPONDER"],weights=[85,15])[0]
    else:
        # DRUG + WILDTYPE = 30% RESPONSE , 70% NON-RESPONSE
        curr_oval = random.choices(["RESPONDER","NON-RESPONDER"], weights=[30,70])[0]

    oval.append(curr_oval)

# 4. DATAFRAME ASSEMBLY 
adsl_1 = pd.DataFrame({
    "STUDYID": studyid,
    "USUBJID": usubjid,
    "SUBJID": subjid,
    "SITEID": siteid,
    "AGE": age,
    "SEX": sex,
    "ARM": arm,        # PLANNED ARM
    "ACTARM": actarm,  # ACTUAL ARM
    "BMKR01": gene,    # BIOMARKER
    "OVAL": oval       # OUTCOME VALUE
})

# 5. QUALITY CONTROL REPORT 
print("\n----SIMULATION COMPLETE. QC REPORT BELOW----\n")
print(adsl_1.head())

print("\n----QC: EFFICACY ANALYSIS (DRUG ARM ONLY)-------\n")
# Providing the logic flow works: Mutated patients should respond, wildtype should not respond
drug_data = adsl_1[adsl_1["ARM"] == "Molecule-X"]
print(pd.crosstab(drug_data["BMKR01"], drug_data["OVAL"]))

