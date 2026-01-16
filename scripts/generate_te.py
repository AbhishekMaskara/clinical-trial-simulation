#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
#--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_te.py
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-09
# PURPOSE           : Synthetic CDISC TDM - TE (TRIAL ELEMENT) Dataset Generator.
#                       Includes ETCD, ELEMENT, TESTRL, TEENRL, TEDUR variables
#                       Matches the R logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. ELEMENT        : TRT_A & TRT_B are being tested as Standard and Experimental drugs resp.
#                   : REST_A & REST_B are being selected as the Washout phase elements.
# 2. TEDUR          : For TRT_A the dosing and rest phase is being defined as 21/7 while for TRT_B it's 14/14
# 3. TESTRL & TEENRL: Rules are defined respectively
#------------------------------------------------------------------------------------------------------------------------------
# SETTING UP THE LIBRARIES
import pandas as pd
import os

# 1. SETUP DIRECTORIES
# we will use ".." to go up one level from "02_scripts" to the root "Helix_ONCO-2026"
script_path = os.path.dirname(os.path.abspath(__file__))
project_root = os.path.dirname(os.path.dirname(script_path))
output_path = os.path.join(project_root,"01_raw_data")

# safety Net for creating the folder if it doesn't exist and no error
os.makedirs(output_path,exist_ok = True) # similar to R's recursive = TRUE

# 2. Define the Data
# We list the rows exactly as we defined in the R script 
df = {
    "STUDYID": ["ONCO-2026-001"] * 6,
    "DOMAIN": ["TE"]*6,
    "ETCD": ["SCRN","TRT_A21","REST_A7","TRT_B14","REST_B14","FUP"],
    "ELEMENT": [
        "Screening Phase",
        "Standard Chemo (ABX-99 10mg)",
        "Standard Rest Period",
        "High Dose Chemo (ABX-99 20mg)",
        "Extensive Rest Period",
        "Survival Follow-up"
    ],
    "TESTRL":[
        "Informed consent Signed",
        "Day 1 of Cycle (ARM A)",
        "Day 22 of Cycle (ARM A)",
        "Day 1 of Cycle (ARM B)",
        "Day 15 of Cycle (ARM B)",
        "End of Treatment/Progression"
    ],
    "TEENRL":[
        "Randomization",
        "Day 21 of Cycle",
        "Day 28 of Cycle",
        "Day 14 of Cycle",
        "Day 28 of Cycle",
        "Death or End of Study"
    ],
    "TEDUR":[
      "P28D",
      "P21D",
      "P7D",
      "P14D",
      "P14D",
      ""  
    ]
}

# 3. Create the DataFrame
df_te = pd.DataFrame(df)

# 4. Save to CSV
# index = FALSE remves the row numbers (0,1,2) same as row.names = FALSE
# na_rep = "" makes sure empty cells are truly empty, not 'NaN' same as na = ""
file_path = os.path.join(output_path,"TE_PY.csv")
df_te.to_csv(file_path, index = False, na_rep="")

print(f"LOG: SUCCES !! TE DOMAIN SAVED TO: {file_path}")
print(df_te)