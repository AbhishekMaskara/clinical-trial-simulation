#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)-----------------------------------------------------------------------------#
#---------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_tv.R
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-13
# PURPOSE           : Synthetic CDISC TDM - TV (TRIAL VISIT) Dataset Generator.
#                       Includes VISITNUM, VISIT, VISITDY, ARM, ARMCD, TVSTRL,TVENRL variables
#                       Matches the Python logic for validation purposes.
# 
#  DERIVATION LOGIC :
# 1. TREATMENT CYCLE:  6 HAPPY CYCLE for each ARM and within ELEMENT's combination of TRT & REST
# 2. VISITNUM       : Defined in the form of decimals for visits and sub-visits for the different epochs  
#--------------------------------------------------------------------------------------------------------------------------------------
# 1. SETTING UP THE PATH FOR THE FILE 
setwd("G:\\Projects\\Helix_ONCO-2026") # The Parent Folder 
output_path <- "01_raw_data"
if (!dir.exists(output_path)){
  dir.create(output_path, recursive = TRUE) # Creating a Safety Net for the Folder. dir.create() function returns value in Logical sense of True/False.
}                                           # recursive = TRUE is same as exists_ok = True in python

# 2. Setting up the required libraries
install.packages(c("dplyr","readr"))
library(dplyr) # Efficient Grammer for Data Manipulation (Filtering,selecting,transforming)
library(readr) # Fast and friendly reading/writting of the rectangular data like CSV

# 3. creating the build_domain function for TV
generate_tv_domain <- function(){
  # Fixed variables for the domain
  study_id <- "ONCO-2026-001"
  domain <- "TV"
  n_cycles <- 6
  cycles_len <- 28
  
  # list definition
  tv_list <- list()
  
  # Define Arms: using the same concept of Dictionaries
  # setting up the Key-Value pair: A(key) - value(Experimental...)
  arms <- list(
    "A" = "Experimental Arm A",
    "B" = "Experimental Arm B"
  )
  
  # names() function extract only the keys
  # arm_code in names(arms): creating the new lists with their keys only
  for (arm_code in names(arms)){
    arm_name <- arms[[arm_code]] # [[]] is used to get the actual contents of the list's element
    v_num <- 1.0
    
    # 1. Screening
    tv_list[[length(tv_list)+1]] <- data.frame(
      STUDYID = study_id, DOMAIN = domain, VISITNUM = v_num , VISIT = "Screening",
      VISITDY = -28 , ARMCD = arm_code , ARM = arm_name , TVSTRL = "Start of Screening Epoch",
      TVENRL = "One hour after start of Visit and Informed consent being signed"
    )
    
    tv_list[[length(tv_list)+1]] <- data.frame(
      STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num + 0.1 , VISIT = "Screening: Vitals & History",
      VISITDY = -28 , ARMCD = arm_code , ARM = arm_name , TVSTRL = "On the same day, but before, the end of Screening Epoch",
      TVENRL = "Four hours after start of visit, but before, the end of Screening Epoch"
    )
    
    tv_list[[length(tv_list)+1]] <- data.frame(
      STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num + 1.0 , VISIT = "Screening: ECG & safety Labs",
      VISITDY = -14 , ARMCD = arm_code , ARM = arm_name , TVSTRL = "Two Weeks after the start of Screening Epoch",
      TVENRL = "Three hours after the start of visit, but before, the end of Screening Epoch"
    )
    
    tv_list[[length(tv_list)+1]] <- data.frame(
      STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num + 2.0 , VISIT = "Screening: Tumor Assessment",
      VISITDY = -7 , ARMCD = arm_code , ARM = arm_name , TVSTRL = "Three Weeks after the start of Screening Epoch",
      TVENRL = "Three hours after the start of visit, but before, the end of Screening Epoch"
    )
    
    v_num <- 4.0
    
    # 2. Treatment Cycles 
    for (i in 1:n_cycles){
      c_start <- 1 + (i-1) * cycles_len
      
      # DAY 1
      tv_list[[length(tv_list)+1]] <- data.frame(
        STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num , VISIT = paste("Cycle",i,"Day 1: Dosage Initiation"),
        VISITDY = c_start , ARMCD = arm_code , ARM = arm_name , TVSTRL = paste("Start of Treatment Element for Cycle:",i),
        TVENRL = "One hour after the start of visit"
      )
      
      tv_list[[length(tv_list)+1]] <- data.frame(
        STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num + 0.1 , VISIT = paste("Cycle",i,"Day 1: Pre-Dose Safety"),
        VISITDY = c_start , ARMCD = arm_code , ARM = arm_name , TVSTRL = "One hour and 30 minutes after start of visit",
        TVENRL = "Four hours after start of visit"
      )
      
      tv_list[[length(tv_list)+1]] <- data.frame(
        STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num + 0.2 , VISIT = paste("Cycle",i,"Day 1: Drug Dispensation"),
        VISITDY = c_start , ARMCD = arm_code , ARM = arm_name , TVSTRL = "Five hours after start of visit, after safety cleared",
        TVENRL = "Five hours and 30 minutes after start of visit"
      )
      
      v_num = v_num + 1.0
      
      # Day 15 (ARM Logic)
      if (arm_code == "A"){
        visit_name <- paste("Cycle",i,"Day 15")
        start_rule <- paste("Two Weeks after start of Treatment Element for Cycle:",i)
      }else{
        visit_name <- paste("Cycle",i,"Day 15: End of Dosing")
        start_rule <- paste("Two Weeks after start of Treatment Element for Cycle:",i)
      }
      
      tv_list[[length(tv_list)+1]] <- data.frame(
        STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num , VISIT = visit_name ,
        VISITDY = c_start + 14 , ARMCD = arm_code , ARM = arm_name , TVSTRL = start_rule,
        TVENRL = ""
      )
      tv_list[[length(tv_list) + 1]] <- data.frame(
        STUDYID=study_id, DOMAIN=domain, VISITNUM=v_num+0.1, VISIT=paste("Cycle", i, "Day 15: Hematology"), 
        VISITDY=c_start+14, ARMCD=arm_code, ARM=arm_name, TVSTRL = "One hour after start of visit",
        TVENRL = "Two hours after start of visit"
      )
      
      v_num = v_num + 1.0
      
      # Day 22 (ARM A ONLY)
      if (arm_code == "A"){
        tv_list[[length(tv_list)+1]] <- data.frame( 
          STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num , 
          VISIT = paste("Cycle",i,"Day 22"), VISITDY = c_start + 21 , ARMCD = arm_code,
          ARM = arm_name , TVSTRL = paste("Three weeks after start of Treatment Element for Cycle:",i),
          TVENRL = "One hour after start of visit"
        )
        v_num = v_num + 1.0
      }
      # Rest Phase Scan (Tumor Scan)(Even Cycles)
        if (i %% 2 == 0){
        tv_list[[length(tv_list)+1]] <- data.frame(
          STUDYID = study_id , DOMAIN = domain , VISITNUM = v_num , VISIT = paste("Cycle",i,"Day 26: Tumor Scan"),
          VISITDY = c_start + 25 , ARMCD = arm_code , ARM = arm_name , TVSTRL = paste("Two days before the end of Cycle:",i),
          TVENRL = "Two hours after the visit"
        )
        v_num = v_num + 1.0
        }
    }
    
    # 3. Follow up
    eot_day <- 1 + (n_cycles * cycles_len)
    tv_list[[length(tv_list) + 1]] <- data.frame(
      STUDYID=study_id, DOMAIN=domain, VISITNUM=100.0, VISIT="End of Treatment", 
      VISITDY=eot_day, ARMCD=arm_code, ARM=arm_name, 
      TVSTRL="Start of Follow-up Epoch", TVENRL="Discontinuation/Death"
    )
    
    for (fu_month in 1:6) {
      tv_list[[length(tv_list) + 1]] <- data.frame(
        STUDYID=study_id, DOMAIN=domain, VISITNUM=200.0+fu_month, 
        VISIT=paste("Follow-Up Month", fu_month), 
        VISITDY=eot_day+(fu_month*30), ARMCD=arm_code, ARM=arm_name, 
        TVSTRL=paste("After 30 days of",fu_month,"Month"), TVENRL= "Discontinuation/Death"
      )
    
    }
  }
  final_tv <- bind_rows(tv_list)
  return(final_tv)
 }  
# creating the final dataset
tv_data <- generate_tv_domain()

# Adding Labels
attr(tv_data$STUDYID,"label") <- "Study Identifier"
attr(tv_data$DOMAIN,"label") <- "Domain Abbreviation"
attr(tv_data$VISITNUM,"label") <- "Visit Number"
attr(tv_data$VISIT,"label") <- "Visit Name"
attr(tv_data$VISITDY,"label") <- "Planned study Day of Visit"
attr(tv_data$ARMCD,"label") <- "Planned Arm Code"
attr(tv_data$ARM,"label") <- "Description of Planned Arm"
attr(tv_data$TVSTRL,"label") <- "Visit Start Rule"
attr(tv_data$TVENRL,"label") <- "Visit End Rule"


# Defining the file path for the csv
file_path = file.path(output_path,"TV_R.csv")
write.csv(tv_data,file = file_path,row.names = FALSE,na="")

# observing the structure of the dataset 
print(paste("LOG: THE TV DOMAIN IS BEING COMPLETED WITH TOTAL ROWS :",nrow(tv_data),"& STRUCTURE :"))

print(str(tv_data))
  

