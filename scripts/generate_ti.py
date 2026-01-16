#-----------------------------CDISC COMPLIANT TRAIL DESIGN MODEL DATASET (TDM)-----------------------------------------------------------------------------#
#---------------------------------------------------------------------------------------------------------------------------------------------------------#
# PROGRAM NAME      : generate_ti.py
# PROTOCOL          : ONCO-2026-001  (Phase 2 Oncology)
# PROGRAMMER        : Abhishek Maskara
# DATE              : 2026-01-16
# PURPOSE           : Synthetic CDISC TDM - TI (TRIAL INCLUSION/EXCLUSION CRITERIA) Dataset Generator.
#                       Includes IETESTCD, IETEST, IECAT, IESCAT, TIRL, TIVERS variables
#                       Matches the R logic for validation purposes.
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

# Setting up the usable libraries
import pandas as pd  # Data Manipulation
import os            # Operating system interface module 

# Setting up the File destination path
script_path = os.path.dirname(os.path.abspath(__file__)) # parent folder directory name
parent_root = os.path.dirname(os.path.dirname(script_path)) # Root folder holding the entire project files
output_path = os.path.join(parent_root,"01_raw_data") # creating the destination folder 
os.makedirs(output_path, exist_ok = True) # Safety net for the pipeline creation for the execution of non-host platform

# Generating the function to create the TI domain
def generate_ti_domain():
    print("----Starting TI Domain Generation---")

    # Defining the fixed variables for the domain
    study_id = "ONCO-2026-001"
    domain = "TI"

    # Defining the Master Rulebook for the TI Domain
    criteria_list = [
        # ----INCLUSION------
        {
            "IETESTCD": "INCL01", "IECAT": "INCLUSION",
            "IESCAT": "ADMINISTRATIVE", "IETEST": "Informed Consent Signed",
            "TIRL": "consent == True" # Python logic
        },
        {
            "IETESTCD": "INCL02", "IECAT": "INCLUSION",
            "IESCAT": "DEMOGRAPHICS", "IETEST": "Age >= 18 Years",
            "TIRL": "age >= 18"
        },
        {
            "IETESTCD": "INCL03", "IECAT": "INCLUSION",
            "IESCAT": "DISEASE CHARACTERISTICS",
            "IETEST": "Histologically confirmed NSCLC",
            "TIRL": "cancer_type == 'NSCLC'"
        },
        {
            "IETESTCD": "INCL04", "IECAT": "INCLUSION",
            "IESCAT": "MOLECULAR BIOLOGY",
            "IETEST": "EGFR Mutation Positive (Exon 19 or L858R)",
            "TIRL": "egfr_status == 'Positive'"  
        },
        {
            "IETESTCD": "INCL05", "IECAT": "INCLUSION",
            "IESCAT": "DISEASE CHARACTERISTICS",
            "IETEST": "Measurable disease per RECIST 1.1 (>= 10 mm)",
            "TIRL": "tumor_size_mm >= 10"
        },
        {
            "IETESTCD": "INCL06", "IECAT": "INCLUSION",
            "IESCAT": "PERFORMANCE STATUS",
            "IETEST": "ECOG Performance Status 0-1",
            "TIRL": "ecog_score <= 1"
        },
        {
            "IETESTCD": "INCL07", "IECAT": "INCLUSION",
            "IESCAT": "SAFETY",
            "IETEST": "Adequate Bone Marrow Function (ANC >= 1.5, Platelets >= 100)",
            "TIRL": "anc >= 1.5 and platelet >= 100"
        },
        # ---EXCLUSION-----
        {
            "IETESTCD": "EXCL01", "IECAT": "EXCLUSION",
            "IESCAT": "PRIOR THERAPY",
            "IETEST": "Prior treatment with EGFR TKI",
            "TIRL": "prior_tki == True"
        },
        {
            "IETESTCD": "EXCL02", "IECAT": "EXCLUSION",
            "IESCAT": "DISEASE CHARACTERISTICS",
            "IETEST": "Unstable Brain Metastases",
            "TIRL": "brain_mets == 'Unstable'"
        },
        {
            "IETESTCD": "EXCL03", "IECAT": "EXCLUSION",
            "IESCAT": "SAFETY",
            "IETEST": "QTc Interval > 470ms",
            "TIRL": "qtc_interval > 470"
        }
    ]

    # BUILDING DATAFRAME
    rows = []

    for items in criteria_list:
        rows.append({
            "STUDYID": study_id,
            "DOMAIN": domain,
            "IETESTCD": items['IETESTCD'],
            "IETEST": items['IETEST'],
            "IECAT": items['IECAT'],
            "IESCAT": items['IESCAT'],
            "TIRL": items['TIRL'],
            "TIVERS": "1.0" 
        })

    df_ti = pd.DataFrame(rows)
    return df_ti

# creating the TI domain
df_ti = generate_ti_domain()
file_path = os.path.join(output_path,"TI_PY.csv")
df_ti.to_csv(file_path, index = False, na_rep= "")

print(f"TI Domain Created. Rows:{len(df_ti)}")
   