
create database project

use project

select * from [dbo].[Insurance_data]

EXEC sp_help Insurance_data

-- checking duplicates

select count(*) from Insurance_data

with duplicate_records as(
select *, ROW_NUMBER() over(partition by customerid order by customerid) row_no
from Insurance_data
)
select * from duplicate_records where row_no > 1

--
select * from Insurance_data
where CustomerID in ('c1','c2','c4')

--
with duplicate_records as(
select *, ROW_NUMBER() over(partition by customerid order by customerid) row_no
from Insurance_data
)
delete from duplicate_records where row_no > 1

-- Checking null values

-- updateing column to find out null
-- datatype is nvarchar
UPDATE Insurance_data
SET claimdate =
    TRY_CONVERT(date, claimdate, 103);

select count(*) null_count from Insurance_data
where ClaimDate is null

alter table insurance_data alter column ClaimDate date

-- droping column

alter table insurance_data drop column claimdate

select * from Insurance_data

-- Adding column age_group

select min(age) from Insurance_data -- 18
select max(age) from Insurance_data -- 87

alter table Insurance_data add Age_group varchar(20)

update Insurance_data
set Age_group = 
        case
            when age <= 24 then 'Young Adult'
            when age <= 60 then 'Adult'
            else 'Elder'
        end

-- Distribution of Age Groups
select age_group, count(age) Age_groups
from Insurance_data
group by Age_group

-- Distribution of Policy Type
select PolicyType, 
count(policytype) as policy_count
from Insurance_data
group by PolicyType

-- claim amount by Policy Type
select PolicyType, 
sum(ClaimAmount) as claim_amount
from Insurance_data
group by PolicyType

-- Premium Amount by Policy Type
select PolicyType, 
sum(PremiumAmount) as Premium_Amount
from Insurance_data
group by PolicyType

-- claim amount by Age group
select age_group,
sum(claimamount) as claim_amount_by_age_group
from Insurance_data
group by Age_group

-- Distribution of ClaimStatus
select ClaimStatus,
count(claimstatus) as claim_count
from Insurance_data
group by ClaimStatus

-- total claim by gender
select Gender,
sum(claimamount) as total_claim
from Insurance_data
group by Gender

-- High Claim Customers
select CustomerID,
sum(claimamount) as total_claim
from Insurance_data
group by CustomerID
order by total_claim desc

-- top profitable policytype
SELECT policytype,
       SUM(premiumamount) - SUM(claimamount) AS profit
FROM insurance_data
GROUP BY policytype
ORDER BY profit DESC;

--monthly cliam trend
select YEAR(PolicyStartDate) as year,
       MONTH(PolicyStartDate) as month,
       round(sum(claimamount),2) as claims
from Insurance_data
group by year(PolicyStartDate),
         month(PolicyStartDate)
order by year,
         month

-- top two month from each year collecting highest claimamount (using sub querie)

select * from (
        select YEAR(PolicyStartDate) as year,
               MONTH(PolicyStartDate) as month,
               sum(claimamount) as total_claim,
               rank() over(partition by YEAR(PolicyStartDate) order by sum(claimamount) desc) as rnk
        from Insurance_data
        group by year(PolicyStartDate),
                 month(PolicyStartDate)
    ) x
where rnk like 1 or rnk like 2

-- Monthly Premium Trend
select YEAR(PolicyStartDate) as year,
       MONTH(PolicyStartDate) as month,
       round(sum(premiumamount),2) as premium
from Insurance_data
group by year(PolicyStartDate),
         month(PolicyStartDate)
order by year,
         month


-- top two month from each year collecting highest premium (using cte)

with cte as(
        select YEAR(policystartdate) as year,
               MONTH(policystartdate) as month,
               round(sum(premiumamount),2) as premium,
               Rank() over (partition by YEAR(policystartdate) order by sum(premiumamount) desc) as rnk
        FROM Insurance_data
        group by year(policystartdate),
                 month(policystartdate)
)
select * from cte where rnk like 1 or rnk like 2

select * from [dbo].[Insurance_data]