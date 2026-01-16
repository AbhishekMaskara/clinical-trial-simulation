#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)-----------------------------------------------------------------------------#
#---------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_tv.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-14
# PURPOSE           : Synthetic CDISC TDM - TV (TRIAL VISIT) Dataset Generator.
#                       Includes VISITNUM, VISIT, VISITDY, ARM, ARMCD, TVSTRL,TVENRL variables
#                       Matches the R logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. TREATMENT CYCLE:  6 HAPPY CYCLE for each ARM and within ELEMENT's combination of TRT & REST
# 2. VISITNUM       : Defined in the form of decimals for visits and sub-visits for the different epochs  
#--------------------------------------------------------------------------------------------------------------------------------------

# SETTING UP THE LIBRARIES 
import pandas as pd        # Data Manipulation
import os                  # Operating System interface communication

# Defining the File path for csv file
script_path = os.path.dirname(os.path.abspath(__file__)) # Parent folder Name of the Script absolute file path
project_root = os.path.dirname(os.path.dirname(script_path)) # Root folder Name of the script or the Folder holding all the files of project
output_path = os.path.join(project_root,"01_raw_data") # Defining the Destination folder 
os.makedirs(output_path, exist_ok = True)  # safety net for Pipeline creation and Cross-Platform file execution



# Creating the function for creation of TV domain
def generating_tv():
    
    # defining the list to contain the rows creating 
    rows = []
    
    # fixing the constant variables 
    study_id = "ONCO-2026-001"
    domain = "TV"
    n_cycles = 6
    cycles_len = 28

    # defining the arms dictinory 
    arms_list = {
        "A": "Experimental Arm A",
        "B": "experimental Arm B"
    }

    # Setting up the loop for creating the observations for each arm 
    for arm_code, arm_name in arms_list.items(): 
        print(f"Processing Arm: {arm_code}...") # Debug Print
        v_num = 1.0
    # Screening phase 
        rows.append({
        "STUDYID": study_id,
        "DOMAIN": domain,
        "VISITNUM": v_num,
        "VISIT": "Screening",
        "VISITDY": -28,
        "ARMCD": arm_code,
        "ARM": arm_name,
        "TVSTRL": "Start of Screening Epoch",
        "TVENRL": "One hour after start of Visit and Informed consent being signed"
    })
        rows.append({
        "STUDYID": study_id,
        "DOMAIN": domain,
        "VISITNUM": v_num + 0.1,
        "VISIT": "Screening: Vitals & History",
        "VISITDY": -28,
        "ARMCD": arm_code,
        "ARM": arm_name,
        "TVSTRL": "On the same day, but before, the end of Screening Epoch",
        "TVENRL": "Four hours after start of visit, but before, the end of Screening Epoch"
    })
        rows.append({
        "STUDYID": study_id,
        "DOMAIN": domain,
        "VISITNUM": v_num + 1.0,
        "VISIT": "Screening: ECG & safety Labs",
        "VISITDY": -14,
        "ARMCD": arm_code,
        "ARM": arm_name,
        "TVSTRL": "Two Weeks after the start of Screening Epoch",
        "TVENRL": "Three hours after the start of visit, but before, the end of Screening Epoch"
    })
        rows.append({
        "STUDYID": study_id,
        "DOMAIN": domain,
        "VISITNUM": v_num + 2.0,
        "VISIT": "Screening: Tumor Assessment",
        "VISITDY": -7,
        "ARMCD": arm_code,
        "ARM": arm_name,
        "TVSTRL": "Three Weeks after the start of Screening Epoch",
        "TVENRL": "Three hours after the start of visit, but before, the end of Screening Epoch"
    })

        v_num = 4.0

    # Treatment Cycles - 6 Cycles for the entire treatment epoch
        for i in range(1,n_cycles+1):
            c_start = 1 + (i - 1) * cycles_len
          # Day 1
            rows.append({
           "STUDYID": study_id,
           "DOMAIN": domain,
           "VISITNUM": v_num ,
           "VISIT": f"Cycle {i} Day 1: Dosage Initiation",
           "VISITDY": c_start,
           "ARMCD": arm_code,
           "ARM": arm_name,
           "TVSTRL": f"Start of Treatment Element for Cycle:{i}",
           "TVENRL": "One hour after the start of visit"
        })
            rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num + 0.1 ,
         "VISIT": f"Cycle {i} Day 1: Day 1: Pre-Dose Safety" ,
         "VISITDY": c_start,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": "One hour and 30 minutes after start of visit",
         "TVENRL": "Four hours after start of visit" 
        })
        
            rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num + 0.2 ,
         "VISIT": f"Cycle {i} Day 1: Day 1: Drug Dispensation" ,
         "VISITDY": c_start,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": "Five hours after start of visit, after safety cleared",
         "TVENRL": "Five hours and 30 minutes after start of visit"
        })
       

            v_num = v_num + 1.0

        # Day 15 logic 
            if arm_code == "A":
              visit_name = f"Cycle {i} Day 15"
              start_rule = f"Two Weeks after start of Treatment Element for Cycle: {i}"
            else:
              visit_name = f"Cycle {i} Day 15: End of Dosing"
              start_rule = f"Two Weeks after start of Treatment Element for Cycle: {i}"

            rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num,
         "VISIT": visit_name ,
         "VISITDY": c_start + 14,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": start_rule ,
         "TVENRL": ""
        })
            rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num + 0.1,
         "VISIT": f"Cycle {i} Day 15: Hematology",
         "VISITDY": c_start + 14,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": "One hour after start of visit",
         "TVENRL": "Two hours after start of visit"
        })

            v_num = v_num + 1.0

        # Day 22 ( Arm A only)
            if arm_code == "A":
             rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num ,
         "VISIT": f"Cycle {i} Day 22",
         "VISITDY": c_start + 21,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": f"Three weeks after start of Treatment Element for Cycle: {i}",
         "TVENRL": "One hour after start of visit"          
        })  
            v_num = v_num + 1.0

        # Rest Phase Scan (Tumor Scan)(Even Cycles)
            if i % 2 == 0:
             rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": v_num ,
         "VISIT": f"Cycle {i} Day 26: Tumor Scan",
         "VISITDY": c_start + 25,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": f"Two days before the end of Cycle: {i}",
         "TVENRL": "Two hours after the visit"          
        })      
            v_num = v_num + 1.0

    # 3. Follow Up 
        eot_days = 1 + (n_cycles * cycles_len)
        rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": 100.0 ,
         "VISIT": "End of Treatment",
         "VISITDY": eot_days,
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": "Start of Follow-up Epoch",
         "TVENRL": "Discontinuation/Death"         
        })    
        for fu_month in range(1,7):
         rows.append({
         "STUDYID": study_id,
         "DOMAIN": domain,
         "VISITNUM": 200.0 + fu_month ,
         "VISIT": f"Follow-Up Month {fu_month}",
         "VISITDY": eot_days + (30 * fu_month),
         "ARMCD": arm_code,
         "ARM": arm_name,
         "TVSTRL": f"After 30 days of {fu_month} Month",
         "TVENRL": "Discontinuation/Death"         
        }) 
    
    
    print(f"--- Finished. Generated {len(rows)} rows. ---")
    return pd.DataFrame(rows)


# 4. SAVE
df_tv = generating_tv()
file_path = os.path.join(output_path,"TV_PY.csv")
df_tv.to_csv(file_path, index = False, na_rep = "")

print(f"TV DOMAIN created. ROWS: {len(df_tv)}")
