#-----------------------------CDISC COMPLIANT CLINICAL TRIAL DATA----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
#--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_adsl_r.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-04
# PURPOSE           : Synthetic CDISC ADSL (Subject-Level) Dataset Generator.
#                       Includes Treatment Arm (ARM) and Actual Arm (ACTARM).
#                       Matches the Python logic for validation purposes.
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
# 1. SETUP for the prerequist
set.seed(42) # GOD MODE: This is the most crucial step to get the computer froze and always get the identical result whenever the code is being run.
             # set.seed() is important for Reproducibility of the data generator 
n_subjects <- 100 # Number of patients
study_id_const <- "ONCO-2026"
site_id_const <- "001"

# 2. GENERATE VARIABLES
# Identifiers using SDTM logic (Concatenation)
subjid <- as.character(101:(100 + n_subjects))
usubjid <- paste0(study_id_const,"-",site_id_const,"-",subjid)

# Demographics & Randomization
age <- sample(30:80, n_subjects, replace = TRUE)
sex <- sample(c("M","F"), n_subjects, replace = TRUE)

# ARM: 50/50 Split
arm <- sample(c("Molecule-X","Placebo"), n_subjects, replace = TRUE, prob = c(0.5,0.5))

# Biomarker : 30% Mutation , 70% Wildtype
gene_status <- sample(c("WILDTYPE","BRCA1","BRCA2"),n_subjects, replace = TRUE, prob = c(0.7,0.15,0.15))

# 3. EFFICACY LOGIC LOOP 
oval <- rep(NA,n_subjects)

for (i in 1:n_subjects){
  if(arm[i] == "Placebo"){
    # PLACEBO : 10% Success
    oval[i] <- sample(c("RESPONDER","NON-RESPONDER"),1, replace = TRUE, prob = c(0.1,0.9))
  }
  else if (arm[i]=="Molecule-X" && gene_status[i] != "WILDTYPE"){
    # DRUG + MUTATION : 85% Success
    oval[i] <- sample(c("RESPONDER","NON-RESPONDER"),1,replace = TRUE, prob = c(0.85,0.15))
  }else{
    # DRUG + WILDTYPE : 30% Success or 70% Miss 
    oval[i] <- sample(c("RESPONDER","NON-RESPONDER"),1,replace = TRUE, prob = c(0.3,0.7))
  }
}

# 4. CREATING THE DATAFRAME 
adsl_1.1 <- data.frame(
  STUDYID = rep(study_id_const, n_subjects),
  USUBJID = usubjid,
  SUBJID = subjid,
  SITEID = rep(site_id_const, n_subjects),
  AGE = age,
  SEX = sex,
  ARM = arm,
  ACTARM = arm,       # Assuming Actual = Planned 
  BMKR01 = gene_status,
  OVAL = oval
)

# 5. QC REPORT 
paste("\n----SIMULATION COMPLETE. QC REPORT BELOW----\n")
print(head(adsl_1.1))

paste("\n-----QC: EFFICACY ANALYSIS (DRUG ARM ONLY)----\n")
# Filter for the Drug to check for the biological responses, creating the frequency table 
drug_only <- subset(adsl_1.1, ARM == "Molecule-X")
print(table(drug_only$BMKR01, drug_only$OVAL))