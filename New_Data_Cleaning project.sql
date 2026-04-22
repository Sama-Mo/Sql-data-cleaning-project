-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways
select * from layoffs;

create table layoffs2
like layoffs;

insert layoffs2
select * from layoffs;

select * from layoffs2;

select * ,
Row_number()over (partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from layoffs2;

select  * 
from(
select company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions ,
Row_number()over (partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from layoffs2
) duplicates
where row_num > 1;

with cte_remduplicates AS
(
select  * 
from(
select company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions ,
Row_number()over (partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from layoffs2
) duplicates
where row_num > 1
) delete from 
cte_remduplicates;


WITH cte_remduplicates AS (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, 
    ROW_NUMBER() OVER (PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
	FROM layoffs2
)
DELETE FROM layoffs2
WHERE (company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num) IN (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num
	FROM cte_remduplicates
) AND row_num > 1;

-- the above statements give an error code so we will do the following

CREATE TABLE `layoffs2_new` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  row_num int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

insert into layoffs2_new 
select * ,
Row_number()over (partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions)
as row_num from layoffs2;

select * from layoffs2_new;

select * from layoffs2_new
where row_num >1;

delete
from layoffs2_new
where row_num >1;

-- 2- standardize
select * from layoffs2_new;


-- change date type from text to date
select `date`
from layoffs2_new;

select `date`
, str_to_date(`date`,'%m/%d/%Y')
from layoffs2_new;

update layoffs2_new
set `date` = str_to_date(`date`,'%m/%d/%Y');

-- it changed but in the columns itself at the left bar it doesn't so lets change it
alter table layoffs2_new
modify column `date` Date;


-- trim unwanted spaces
select * from layoffs2_new;

select company from layoffs2_new;

select distinct(trim(company)), company from layoffs2_new;

select company , trim(company) from layoffs2_new;

update layoffs2_new
set company = trim(company);

select distinct industry
from layoffs2_new
order by 1;

select industry 
from layoffs2_new
where industry like 'Crypto%';

update layoffs2_new 
set industry = 'Crypto'
where industry like 'Crypto%';


select * from layoffs2_new
where industry is null 
or industry =''
order by industry;

SELECT *
FROM layoffs2_new
WHERE company LIKE 'Bally%';
-- nothing wrong here
SELECT *
FROM layoffs2_new
WHERE company LIKE 'airbnb%';

-- we should set the blanks to nulls since those are typically easier to work with
UPDATE layoffs2_new
SET industry = NULL
WHERE industry = '';

-- now if we check those are all null

SELECT *
FROM layoffs2_new
WHERE industry IS NULL 
OR industry = ''
ORDER BY industry;


update layoffs2_new t1
join layoffs2_new t2 
on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;

-- -----------
select * from layoffs2_new;

select distinct country from layoffs2_new;

select distinct country , trim(trailing '.' from country) from layoffs2_new;

UPDATE layoffs2_new
SET country = TRIM(TRAILING '.' FROM country);



-- 4. remove any columns and rows we need to

select * from layoffs2_new 
where total_laid_off is null
and percentage_laid_off is null;


delete from  layoffs2_new 
where total_laid_off is null
and percentage_laid_off is null;

select * from layoffs2_new;

alter table layoffs2_new
drop column row_num;