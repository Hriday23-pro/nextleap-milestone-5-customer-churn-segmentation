# Customer Churn & Segmentation Analysis — NextLeap Milestone 5

A PostgreSQL analysis of a 100,000-customer credit-card case dataset, paired with a 13-page visual report. This is a case-study analysis of observed associations, not proof that a factor caused churn.

## Files

- [Read the analysis report](Customer_Churn_Segmentation_Report.pdf)
- [Explore the PostgreSQL queries](Customer_Churn_Segmentation_Analysis.sql)

## Approach

I checked customer counts and uniqueness, established the 19.46% overall churn baseline (19,458 of 100,000), then compared profile, payment, service, and engagement segments by churn rate, group size, and share of total churn. The report prioritizes sizeable segments and discusses practical retention tests and limitations.

## Selected findings

- Customers with two or more payment delays had a 55.80% churn rate, versus 12.46% for those with none.
- Support satisfaction and complaint counts also separated high- and low-churn groups.
- Behavioural signals were more useful than demographic profile in this dataset; the analysis does not establish causality.

To rerun the SQL, import the case CSV into PostgreSQL as churn_customers using the table structure in the script. The underlying CSV is not included here.

**Author:** Hriday Pratim Barman · NextLeap Business Analyst Fellowship
