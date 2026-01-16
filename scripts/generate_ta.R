#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)-----------------------------------------------------------------------------#
#---------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_ta.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-09
# PURPOSE           : Synthetic CDISC TDM - TA (TRIAL ARM) Dataset Generator.
#                       Includes ARMCD,ARM,TAETORD,ETCD,ELEMENT,TABRANCH,TATRANS variables
#                       Matches the Python logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. TREATMENT CYCLE:  6 HAPPY CYCLE for each ARM for the ELEMENT combination TRT & REST
# 2. TABRANCH       :  For each ARM and related ELEMENT Screening , Branching rule is set for Randomization to the Treatment Arm.
# 3. TATRANS        :  For first 5 Cycles realted ELEMENT Rest, Treatment group transfer to ELEMENT Follow-up when the Disease Progress/Tumour increases.
#----------------------------------------------------------------------------------------------------------------------------------------------------------
# 1. SETTING UP THE PATH FOR OUTPUT
setwd("G://Projects//Helix_ONCO-2026") # parent directory
output_dir <- "01_raw_data" # destination folder 
if (!dir.exists(output_dir)){
  dir.create(output_dir, recursive = TRUE) #  recursive = TRUE is similar to exist_ok = True in python, defensive programming 
}

# 2. Defining the user-defined function for the creation of the rows for the specific arms 
# Defining the function
build_arm <- function(arm_cd,trt_elem,rest_elem,total_cycles = 6){
  # 1. Defining the Screening epoch for the arm
  df_scr <- data.frame(
    STUDYID = "ONCO-2026-001",
    DOMAIN = "TA",
    ARMCD = arm_cd,
    ARM = paste("Experimental Arm",arm_cd),
    TAETORD = 1,
    ETCD = "SCRN",
    ELEMENT = "Screening Phase",
    TABRANCH = paste("Randomized to",arm_cd),
    TATRANS = "",
    EPOCH = "SCREENING"
  )
  
  # Defining the variables to hold defined ELEMENT for resp ETCD, reffer to TE domain
  
  elem = ifelse(trt_elem == "TRT_A21","Standard Chemo (ABX-99 10 mg)","High Dose Chemo (ABX-99 20 mg)")
  r_elem = ifelse(rest_elem == "REST_A7","Standard Rest Period","Extended Rest Period")
  
  # 2.Setting up the loop logic for the cyclic Treatment epoch
  # Putting a counter for maintaining TAETORD logic inside the loop 
  order_counter = 2
  cycle_rows <- list() # creating the empty list for the storage
  for (i in 1:total_cycles){
    # 1. defining the row for the treatment arm in the treatment epoch
    row_trt <- data.frame(
      STUDYID = "ONCO-2026-001",
      DOMAIN = "TA",
      ARMCD = arm_cd,
      ARM = paste("Experimental Arm",arm_cd),
      TAETORD = order_counter,
      ETCD = trt_elem,
      ELEMENT = elem,
      TABRANCH = "",
      TATRANS = "",
      EPOCH = "TREATMENT"
    )
    # setting up container list to hold created row_trt
   
    cycle_rows[[length(cycle_rows)+1]] <- row_trt
    order_counter = order_counter + 1
    
    # defining the rule for TATRANS for REST element
    trans_rule = ifelse(i< total_cycles,"If Disease progression, go to Follow-up Epoch","")
    
    # 2. Setting up the row for the rest element in the treatment epoch 
    
    row_rest <- data.frame(
      STUDYID = "ONCO-2026-001",
      DOMAIN = "TA",
      ARMCD = arm_cd,
      ARM = paste("Experimental Arm",arm_cd),
      TAETORD = order_counter,
      ETCD = rest_elem,
      ELEMENT = r_elem,
      TABRANCH = "",
      TATRANS = trans_rule,
      EPOCH = "TREATMENT"
    )
    # setting up container list to hold created row_rest
    cycle_rows[[length(cycle_rows)+1]] <- row_rest   # list in R acts as container which can hold a numeric value, a character value and an entire dataframe structure 
    order_counter = order_counter + 1              # list[[]] is the way of addressing the particular element & list[[len(list)+1]] is a classic way of creating a new element in it 
  }
  
  # now calling up all the created rows together in a single table
  df_trt <- do.call(rbind,cycle_rows)
  
  # 3. creating the list for the Follow-up Epoch
  df_fup <- data.frame(
    STUDYID = "ONCO-2026-001",
    DOMAIN = "TA",
    ARMCD = arm_cd,
    ARM = paste("Experimental Arm",arm_cd),
    TAETORD = order_counter,
    ETCD = "FUP",
    ELEMENT = "Survival Follow-up",
    TABRANCH = "",
    TATRANS = "",
    EPOCH = "FOLLOW-UP"
  )
  
  # 4. Now finally creating the entire compiled dataset for the domain
  df_final <- rbind(df_scr,df_trt,df_fup)
  
  return(df_final)
}

# Now building the arms for the domain 
df_ta_1 <-build_arm(arm_cd="A",trt_elem="TRT_A21",rest_elem="REST_A7")
df_ta_2 <-build_arm(arm_cd="B",trt_elem="TRT_B14",rest_elem="REST_B14")

# Final merge of the two dataset created 
df_ta <- rbind(df_ta_1,df_ta_2)

# Adding labels
attr(df_ta$STUDYID,"label") <- "Study Identifier"
attr(df_ta$DOMAIN,"label") <- "Domain Abbreviation"
attr(df_ta$ARMCD,"label") <- "Planned Arm Code"
attr(df_ta$ARM,"label") <- "Description of Planned Arm"
attr(df_ta$TAETORD,"label") <- "Planned Order of Element within Arm"
attr(df_ta$ETCD,"label") <- "Element Code"
attr(df_ta$ELEMENT,"label") <- "Description of Element"
attr(df_ta$TABRANCH,"label") <- "Branch"
attr(df_ta$TATRANS,"label") <- "Transition Rule"
attr(df_ta$EPOCH,"label") <- "Epoch"

# Defining the filepath for the csv
file_path = file.path(output_dir,"TA_R.csv")
write.csv(df_ta,file = file_path,row.names = FALSE,na="")

# observing the structure of the dataset 
print(paste("LOG: THE TA DOMAIN IS BEING COMPLETED WITH TOTAL ROWS :",nrow(df_ta),"& STRUCTURE :"))

print(str(df_ta))