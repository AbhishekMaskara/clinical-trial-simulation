#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)-----------------------------------------------------------------------------#
#---------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_ti.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-16
# PURPOSE           : Synthetic CDISC TDM - TI (TRIAL INCLUSION/EXCLUSION CRITERIA) Dataset Generator.
#                       Includes IETESTCD, IETEST, IECAT, IESCAT, TIRL, TIVERS variables
#                       Matches the Python logic for validation purposes.
# 
#  DERIVATION LOGIC :
# INCL01 (Administrative): Verifies the subject has voluntarily signed informed consent before any trial activities.
# INCL02 (Demographics): Ensures the subject is an adult (>= 18 years) capable of legal consent.
# INCL03 (Disease Type): Confirms the specific diagnosis of Non-Small Cell Lung Cancer (NSCLC).
# INCL04 (Biomarker): Requires the presence of the specific EGFR driver mutation targeted by the drug.
# INCL05 (Measurability): Mandates measurable tumor lesions (>= 10mm) to allow quantitative tracking of drug efficacy.
# INCL06 (Performance): Selects patients who are fit enough (ECOG 0-1) to withstand potential treatment toxicity.
# INCL07 (Safety Baseline): Ensures adequate immune (ANC) and clotting (Platelets) function to safely start therapy.
# EXCL01 (Prior Therapy): Excludes patients who have already developed resistance to similar EGFR-targeted drugs.
# EXCL02 (CNS Status): Filters out high-risk patients with active/untreated brain metastases.
# EXCL03 (Cardiac Safety): Disqualifies patients with existing heart rhythm risks (QTc prolongation) to prevent cardiac arrest.
#------------------------------------------------------------------------------------------------------------------------------------------------

# Setting up the file path for CSV files
setwd("G:\\Projects\\Helix_ONCO-2026") # Parent Folder
output_path <- "01_raw_data" # Destination Folder
if (!dir.exists(output_path)){
  dir.create(output_path, recursive = TRUE) # Safety net for the pipeline creation and cross- platform working 
}

# Setting up the important libraries for the work 
install.packages(c("dplyr","readr"))
library(dplyr) # Data Manipulation
library(readr) # Reading/Writting the rectangular data like CSV

# Creating the function for domain creation
generating_ti_domain <- function(){
  # defining the fixed variables 
  study_id <- "ONCO-2026-001"
  domain <- "TI"
  
  # defining the list as the container
  ti_list <- list()
  
  #----INCLUSION CRITERIA---------
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL01",
    IETEST = "Informed Consent Signed", IECAT = "INCLUSION",
    IESCAT = "ADMINISTRATIVE", TIRL = "consent == TRUE",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL02",
    IETEST = "Age >= 18 years", IECAT = "INCLUSION",
    IESCAT = "DEMOGRAPHICS", TIRL = "age >= 18",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL03",
    IETEST = "Histologically confirmed NSCLC", IECAT = "INCLUSION",
    IESCAT = "DISEASE CHARACTERISTICS", TIRL = "cancer_type == 'NSCLC'",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL04",
    IETEST = "EGFR Mutation Positive (Exon 19 or L858R)", IECAT = "INCLUSION",
    IESCAT = "MOLECULAR BIOLOGY", TIRL = "egfr_status == 'Positive'",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL05",
    IETEST = "Measurable disease per RECIST 1.1 (>= 10mm)", IECAT = "INCLUSION",
    IESCAT = "DISEASE CHARACTERISTICS", TIRL = "tumor_size_mm >= 10",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL06",
    IETEST = "ECOG Performance Status 0-1", IECAT = "INCLUSION",
    IESCAT = "PERFORMANCE STATUS", TIRL = "ecog_score <= 1",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "INCL07",
    IETEST = "Adequate Bone Marrow Function (ANC >= 1.5, Platelets >= 100)", IECAT = "INCLUSION",
    IESCAT = "SAFETY", TIRL = "anc >= 1.5 & platelet >= 100",
    TIVERS = "1.0"
  )
  #-------EXCLUSION------------
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "EXCL01",
    IETEST = "Prior treatment with EGFR TKI", IECAT = "EXCLUSION",
    IESCAT = "PRIOR THERAPY", TIRL = "prior_tki == TRUE",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "EXCL02",
    IETEST = "Unstable Brain Metastases", IECAT = "EXCLUSION",
    IESCAT = "DISEASE CHARACTERISTICS", TIRL = "brain_mets == 'Unstable'",
    TIVERS = "1.0"
  )
  ti_list[[length(ti_list)+1]] <- data.frame(
    STUDYID = study_id, DOMAIN = domain, IETESTCD = "EXCL03",
    IETEST = "QTc Interval > 470ms", IECAT = "EXCLUSION",
    IESCAT = "SAFETY", TIRL = "qtc_interval > 470",
    TIVERS = "1.0"
  )

final_ti <- bind_rows(ti_list) # appending all the list elements as rows to get final dataframe
return(final_ti)
 
}

# creating the TI dataset
ti_data <- generating_ti_domain()

# Adding Labels 
attr(ti_data$STUDYID,"label") <- "Study Identifier"
attr(ti_data$DOMAIN,"label") <- "Domain Abbreviation"
attr(ti_data$IETESTCD,"label") <- "Incl/Excl Criterion Short Name"
attr(ti_data$IETEST,"label") <- "Inclusion/Exclusion Criterion"
attr(ti_data$IECAT,"label") <- "Inclusion/Exclusion Category"
attr(ti_data$IESCAT,"label") <- "Inclusion/Exclusion Subcategory"
attr(ti_data$TIRL,"label") <- "Inclusion/Exclusion Criterion Rule"
attr(ti_data$TIVERS,"label") <- "Protocol Criteria Versions"

# saving the file 
file_path = file.path(output_path,"TI_R.csv")
write.csv(ti_data,file = file_path,row.names = FALSE,na="")

# observing the structure of the dataset 
print(paste("LOG: THE TI DOMAIN IS BEING COMPLETED WITH TOTAL ROWS :",nrow(ti_data),"& STRUCTURE :"))

print(str(ti_data))
