#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
#--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_ta.py
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-09
# PURPOSE           : Synthetic CDISC TDM - TA (TRIAL ARM) Dataset Generator.
#                       Includes ARMCD,ARM,TAETORD,ETCD,ELEMENT,TABRANCH,TATRANS variables
#                       Matches the R logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. TREATMENT CYCLE:  6 HAPPY CYCLE for each of ARM for the ELEMENT combination TRT & REST
# 2. TABRANCH       :  For each ARM and related ELEMENT Screening , Branching rule is set for Randomization to the Treatment Arm.
# 3. TATRANS        :  For first 5 Cycles realted ELEMENT Rest, Treatment group transfer to ELEMENT Follow-up when the Disease Progress/Tumour increases.
#----------------------------------------------------------------------------------------------------------------------------------------------------------
# SETTING UP THE LIBRARIES 
import pandas as pd # Data Manipulation ( Pythin data analysis library)
import os           # Operating system Interface module 

# 1. SETUP PATH FOR THE OUTPUT_CSV
script_path = os.path.dirname(os.path.abspath(__file__)) # Parent folder path
project_root = os.path.dirname(os.path.dirname(script_path)) # Root folder path
output_path = os.path.join(project_root,"01_raw_data") # Destination folder path

# Safety net for the path creation 
# Defensive Programming - Pipeline specification
os.makedirs(output_path, exist_ok = True)

# 2. Defining the ARMS configuration ( OUTLINE LOGIC LOOP FOR THE TA DATASET)
# defining a function for the creation of the logic 
rows = []
def build_arm(arm_cd,trt_elem,rest_elem,total_cycles = 6):
    #----A. SCREENING (BRANCHING POINT)-----
    rows.append({
        "STUDYID": "ONCO-2026-001",
        "DOMAIN": "TA",
        "ARMCD": arm_cd,
        "ARM": f"Experimental Arm {arm_cd}",
        "TAETORD": 1,
        "ETCD": "SCRN",
        "ELEMENT": "Screening Phase",
        "TABRANCH": f"Randomized to {arm_cd}",
        "TATRANS": "",
        "EPOCH": "SCREENING"
    })
    
    if trt_elem == "TRT_A21":
        elem = "Standard Chemo (ABX-99 10 mg)"
    else:
        elem = "High Dose Chemo (ABX-99 20 mg)"
    
    if rest_elem == "REST_A7":
        r_elem = "Standard Rest Period"
    else:
        r_elem = "Extended Rest Period"
    
    order_counter = 2
    
    for i in range(1, total_cycles +1):
        # 1. Treatment Element (Natural Flow -> No TATRANS needed per your def)
        rows.append({
            "STUDYID": "ONCO-2026-001",
            "DOMAIN": "TA",
            "ARMCD": arm_cd,
            "ARM": f"Experimental Arm {arm_cd}",
            "TAETORD": order_counter,
            "ETCD": trt_elem,
            "ELEMENT": elem,
            "TABRANCH": "",
            "TATRANS": "",
            "EPOCH": "TREATMENT"
        })

        order_counter += 1
        # 2. REST ELEMENT
        # RULE : Populating for Cycles 1-5 with the TATRANS while being Blank for the Cycle number 6
        if i < total_cycles:
          trans_rule = "If Disease progression, go to Follow-up Epoch"
        elif i == total_cycles:
          trans_rule = ""
        
        rows.append({
          "STUDYID": "ONCO-2026-001",
          "DOMAIN": "TA",
          "ARMCD": arm_cd,
          "ARM" : f"Experimental Arm {arm_cd}",
          "TAETORD": order_counter,
          "ETCD": rest_elem,
          "ELEMENT": r_elem,
          "TABRANCH": "",
          "TATRANS": trans_rule,
          "EPOCH": "TREATMENT"
        })
        
        order_counter +=1  

    # 3. FOLLOW-UP ELEMENT
        
    rows.append({
          "STUDYID": "ONCO-2026-001",
          "DOMAIN": "TA",
          "ARMCD": arm_cd,
          "ARM" : f"Experimental Arm {arm_cd}",
          "TAETORD": order_counter ,
          "ETCD": "FUP",
          "ELEMENT": "Survival Follow-up",
          "TABRANCH": "",
          "TATRANS": "",
          "EPOCH": "FOLLOW-UP"
          })
        

# 3. Building Both the ARMS 
build_arm(arm_cd="A",trt_elem="TRT_A21",rest_elem="REST_A7")
build_arm(arm_cd="B",trt_elem="TRT_B14",rest_elem="REST_B14")

# 4. SAVE
df_ta = pd.DataFrame(rows)
file_path = os.path.join(output_path,"TA_PY.csv")
df_ta.to_csv(file_path, index = False, na_rep = "")

print(f"TA DOMAIN created. ROWS: {len(df_ta)}")

