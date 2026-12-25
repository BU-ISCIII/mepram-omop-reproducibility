# Table shells of S3, S4 and S5 Table (published supplementary tables, without their values)

## S3 Table. Demographic, epidemiological and clinical characteristics of the study population

Columns: Overall | Sepsis+/BC+ | Sepsis+/BC- | Sepsis-/BC+ | Sepsis-/BC- | P-value

Every row except Age, Charlson index and SOFA prints n and % per column; % is over all patients of the column.
Age prints median (IQR); Charlson index and SOFA print mean (SD).

Sections and rows (in printed order): see `rows.csv` (rows s3_04 to s3_90).

Footnote: Sepsis+/BC+: patients with positive blood culture and sepsis; Sepsis+/BC-: patients with sepsis and negative
blood culture; Sepsis-/BC+: patients with positive blood culture without sepsis; Sepsis-/BC-: patients with negative
blood culture and without sepsis; IQR: interquartile range; MDRO: multidrug-resistant microorganisms. Symptoms: each
patient is counted in every symptom recorded, so the same patient may appear in more than one row. P values: chi-squared
test without continuity correction for categorical variables; Kruskal-Wallis test for age, Charlson index and SOFA;
chi-squared goodness-of-fit test against equal group sizes for the number of patients.

## S4 Table. Aetiology per group of patients with bloodstream infection

Columns: Overall | Sepsis+/BC+ | Sepsis-/BC+ | P-value

Rows: Escherichia coli, Klebsiella pneumoniae, Staphylococcus aureus, Pseudomonas aeruginosa, Streptococcus pneumoniae,
Other Enterobacterales, Other bacteria, Total isolates, Total patients with bacteraemia.

Footnote: Sepsis+/BC+: patients with positive blood culture and sepsis; Sepsis-/BC+: patients with positive blood culture
without sepsis. Percentages are calculated over isolates. P values: chi-squared test without continuity correction.

## S5 Table. Resistance phenotype in blood culture per group of patients with bloodstream infection

Columns: Overall | Sepsis+/BC+ | Sepsis-/BC+ | P-value

Rows: the 12 resistance phenotypes (rows s5_03 to s5_15 of `rows.csv`), Total MDRO isolates, Total isolates,
Total patients with bacteraemia.

Footnote: Sepsis+/BC+: patients with positive blood culture and sepsis; Sepsis-/BC+: patients with positive blood culture
without sepsis. Percentages are calculated over the multidrug-resistant isolates of each column. P values: chi-squared
test without continuity correction comparing Sepsis+/BC+ with Sepsis-/BC+, among multidrug-resistant isolates for each
phenotype and among all isolates (MDRO vs non-MDRO) for total MDRO isolates.
