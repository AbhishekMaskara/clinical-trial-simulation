#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
#--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_te.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-08
# PURPOSE           : Synthetic CDISC TDM - TE (TRIAL ELEMENT) Dataset Generator.
#                       Includes ETCD, ELEMENT, TESTRL, TEENRL, TEDUR variables
#                       Matches the Python logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. ELEMENT        : TRT_A & TRT_B are being tested as Standard and Experimental drugs resp.
#                   : REST_A & REST_B are being selected as the Washout phase elements.
# 2. TEDUR          : For TRT_A the dosing and rest phase is being defined as 21/7 while for TRT_B it's 14/14
# 3. TESTRL & TEENRL: Rules are defined respectively
#--------------------------------------------------------------------------------------------------------------------------------------------------------#
# 1. SETUP 
# In R, we usually set the working directory or use relative paths
# Ideally, setting up the same working directory for R scripts as Python ones

setwd("G://Projects//Helix_ONCO-2026")   # parent directory
output_dir <- "01_raw_data"   # target path directory in the parent folder
if (!dir.exists(output_dir)){
  dir.create(output_dir, recursive = TRUE) # recursive = TRUE is the safety net to create the entire folder path if root folder is missing without error
}

message("LOG: Generating TE (Trial Elements) in ",output_dir,"...")

#-----------------------------------------------
# TE - TRIAL ELEMENTS (THE Ingredients)
#-----------------------------------------------

# In R, we build the dataframe by defining the column (Vectors)
df_te <- data.frame(
  STUDYID = "ONCO-2026-001",
  DOMAIN = "TE",
  
  ETCD = c(
    "SCRN",
    "TRT_A21",
    "REST_A7",
    "TRT_B14",
    "REST_B14",
    "FUP"
  ),
  
  ELEMENT = c(
    "Screening Phase",
    "Standard Chemo (ABX-99 10mg)",
    "Standard Rest Period",
    "High Dose Chemo (ABX-99 20 mg)",
    "Extended Rest Period",
    "Survival Follow-up"
  ),
  
  TESTRL = c(
    "Informed Consent Signed",
    "Day 1 of Cycle (ARM A)",
    "Day 22 of Cycle (ARM A)",
    "Day 1 of Cycle (ARM B)",
    "Day 15 of Cycle (ARM B)",
    "End of Treatment / Progression"
  ),
  
  TEENRL = c(
    "Randomization",
    "Day 21 of Cycle",
    "Day 28 of Cycle",
    "Day 14 of Cycle",
    "Day 28 of Cycle",
    "Death or End of Study"
  ),
  
  TEDUR = c(
    "P28D", # SCREENING MAX WINDOW
    "P21D", # ARM A DRUG
    "P7D",  # ARM A REST
    "P14D", # ARM B DRUG
    "P14D", # ARM B REST
    ""      # FUP (Unknown Duration)
  ),
  
  stringsAsFactors = FALSE # Good practice to keep text as text 
                          # Force R to convert text into editable strings instead of rigid factors
)

# ADDING LABELS 
attr(df_te$STUDYID, "label") <- "Study Identifier"
attr(df_te$DOMAIN,"label") <- "Domain Abbreviation"
attr(df_te$ETCD, "label") <- "Element Code"
attr(df_te$ELEMENT,"label") <- "Description of Element"
attr(df_te$TESTRL,"label") <- "Rule for start of Element"
attr(df_te$TEENRL,"label") <- "Rule for End of Element"
attr(df_te$TEDUR,"label") <- "Planned Duration of Element"

# EXPORT OF CSV FILE

file_path <- file.path(output_dir,"TE_R.csv")
write.csv(df_te, file_path, row.names = FALSE, na = "") # row.names = FALSE removes Row indeces(1,2,3..) & na = "" replaces any NA with Blanks

message("TE is Generated successfully via R.")
print(str(df_te))
