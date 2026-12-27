create database Ecommerce_sales_analysis;

use Ecommerce_customer_analysis;
-- For Checking that data rows are completed loaded or not:
select count(*) as Rows_2009_2010 from dbo.[Year_2009_2010];
select count(*) as Rows_2010_2011 from dbo.[Year_2010_2011];


-- Here we Combining both file's into one table: 

select Invoice , StockCode , Description , Quantity ,
       coalesce(
           try_convert(datetime2 , InvoiceDate , 120),
           try_convert(datetime2 , InvoiceDate , 105)
       ) as Invoice_Date,

           try_convert(decimal(10 , 2) , Price) as Price,
           Customer_ID , Country , 'Year_2009_2010' as Source_Sheet
into dbo.retail_combined
from dbo.[Year_2009_2010]

union all

select Invoice , StockCode , Description , Quantity ,
       coalesce(
           try_convert(datetime2 , InvoiceDate , 120),
           try_convert(datetime2 , InvoiceDate , 105)
       ) as Invoice_Date,

           try_convert(decimal(10 , 2) , Price) as Price,
           Customer_ID , Country , 'Year_2010_2011' as Source_Sheet

from dbo.[Year_2010_2011];

-- Here we ckeck that null values :

select count(*) as Total_Rows from dbo.[retail_combined];
select count(*) as failed_dates from dbo.retail_combined where Invoice_Date is null;
select count(*) as failed_price from dbo.retail_combined where Price is null;

select * from dbo.retail_combined;



with raW_dataset as (
select * , 
ROW_NUMBER() over(partition by Invoice , StockCode , Quantity , Description , Invoice_Date , Price , Customer_ID , Country order by (select null)) as row_num
from dbo.retail_combined
 )

select Invoice , StockCode , Quantity , Description , Invoice_Date , Price , Customer_ID , Country , Source_Sheet
into dbo.retail_cleaned
from raw_dataset
where row_num = 1;

select * from dbo.retail_cleaned;
 