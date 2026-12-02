# Financial Transactions Fraud Dashboard

An end-to-end analytics project that turns raw CSV files into PostgreSQL views and an interactive two-page Power BI dashboard showing where, when and for whom card fraud occurs.

## Dashboard preview

### Page 1: Overview
![Overview page](dashboard/Customer_Profile.PNG)

### Page 2: Customer Profile
![Customer profile page](dashboard/Overview.PNG)

## Business questions

1. How common is fraud, and how much of the data can we actually measure?
2. Which transaction types (channel, amount, merchant category) carry the highest fraud risk?
3. Is fraud getting better or worse over time?
4. Which customer groups (age, credit score, income) are affected most?

## Key findings

- **Overall fraud rate is 0.16%** (5,609 fraud transactions out of 3,581,984 labelled transactions), about 1 in 640.
- **Fraud rises sharply with transaction amount.** Transactions of $500+ have a 1.35% fraud rate, versus roughly 0.1% for small purchases.
- **Online transactions of $500+ are the riskiest segment** at 3.54%, around 20 times the overall rate.
- **Some merchant categories stand out**, led by furniture and home furnishings, precious stones and metals, and electronics stores (about 5–9%).
- **Customer differences are small.** Customers aged 65+ (0.19%) and those under 25 (0.17%) show the highest rates among age bands, and the lowest income band (under $30k) has the highest income-band rate. Fraud rate also rises slightly with credit score band.
- **Monthly fraud rate** moves between roughly 0.12% and 0.27% from Dec 2017 onward, with no clear long-term trend.

## Data

- **Source:** Kaggle, *Financial Transactions Dataset: Analytics* (CaixaBank Tech, 2024 AI Hackathon).
- **Scope used:** a subset of the original dataset, covering 2016–2019, in five tables: `transactions`, `fraud_labels`, `cards`, `users`, `mcc_codes`.
- **Size:** 5,346,183 transactions.

### Data quality notes

- **Only 67% of transactions have a fraud label** (3,581,984 of 5,346,183). Every fraud rate in this project is calculated as `fraud transactions ÷ labelled transactions`, never over unlabelled rows.
- **Fraud labels appear to be missing for Jan–Oct 2017.** Those months show zero fraud across about 79K labelled transactions each month, which is not realistic. The monthly trend chart therefore starts in **Dec 2017**. Other charts still include these months, so overall rates may be slightly understated.
- **Small-sample cells.** Some segments (for example online refunds, or very small merchant categories) have few labelled transactions and can show extreme rates. The category chart excludes categories with fewer than 1,000 labelled transactions.

## Tools

- **PostgreSQL** and **DBeaver** for data import, cleaning and SQL views
- **Power BI Desktop** for modelling, DAX measures and visuals

## How it was built

1. Imported the five CSVs into a local PostgreSQL database (`finance_db`).
2. Checked label coverage and the values of `is_fraud` before building anything.
3. Created aggregated SQL views for Power BI: monthly fraud counts, fraud by customer age, credit score and income band, plus views by merchant category and by channel and amount band. 
4. Validated each view in SQL against the known totals (5,346,183 / 3,581,984 / 5,609) and again with test cards in Power BI.
5. Loaded the views into Power BI (Import mode) and wrote DAX measures, for example:

```
Fraud Rate % = DIVIDE(SUM(fraud_txns), SUM(labelled_txns))
Label Coverage % = DIVIDE([Labelled Txns], [Total Txns])
```

6. Designed the two-page report with a shared header, KPI cards, heatmap-style matrices and a page navigator.

## Dashboard contents

**Overview**
- KPI cards: total transactions, labelled transactions, label coverage, fraud transactions, fraud rate
- Fraud rate by merchant category
- Fraud rate by amount band
- Fraud rate by channel × amount band (heatmap matrix)
- Monthly fraud rate (Dec 2017 onward)

**Customer Profile**
- Fraud rate by age band, credit score band and income band
- Fraud rate by age × credit score band (heatmap matrix)

## Limitations and future improvements

- Labels cover only part of the data, so rates describe labelled transactions, not all transactions.
- Customer-level differences are small and some age × credit cells are based on few transactions, so treat them as indicative.
- Possible extensions: slicers (year, channel, card brand), a fraud-loss ($) view, fraud by merchant state, and a model-based risk score.

## Repository structure

```
├── README.md
├── sql/                 # view definitions
├── powerbi/             # .pbix file
└── dashboard/           # dashboard screenshots
```
