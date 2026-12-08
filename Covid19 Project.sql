-- checking both tables
select *   
From Covid_Deaths

 select *
 From covid_vaccinations
 ;

-- selecing the location of the data we are going to use first

select location, date, total_cases, new_cases, total_deaths, population
from covid_deaths 
Where continent is not null 
order by 1,2
 ;


-- looking at total cases vs total deaths

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from covid_deaths 
order by 1,2



-- Shows percentage of dying if you get covid in the uk
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from covid_deaths 
where location like '%united kingdom%'  ;


-- comparing Totcal Cases vs Percent Population Infected

Select Location, date, Population, total_cases,  (total_cases/population)*100 as PercentPopulationInfected
From Covid_Deaths
order by 1,2





-- shows the percentage of population that got covid in the uk
select location, date, total_cases ,population, (total_cases/population)*100 as PercentagePopulationInfected
from covid_deaths 
where location like '%united kingdom%' 
order by 1,2
;

-- looking at counteries with the Highest Infection rate compared to the population
select location,population , max(total_cases) as HighestInfectionCount, MAX((total_cases)/population)*100 as PercentagePopulationInfected
from covid_deaths
where continent is not null  
group by location, population 
order by PercentagePopulationInfected desc ;

-- different countries highest death count per population
select location, MAX(cast(total_deaths as float)) as TotalDeathCount
from covid_deaths 
Where continent IS NOT NULL
group by location 
order by TotalDeathCount desc ;

-- Total deaths by continent
select continent, MAX(cast(total_deaths as float)) as TotalDeathCount
from covid_deaths 
Where continent IS NOT NULL
group by continent 
order by TotalDeathCount desc ;

-- Global numbers
SELECT  sum(new_cases) as Total_cases,
sum(CAST(new_deaths as float)) as Total_deaths,
 sum(CAST(new_deaths as float))/sum(new_cases) *100 as DeathPercentage
FROM covid_deaths
WHERE continent is not null
ORDER BY 1,2
;


-- Total population vs Vaccinations
-- Shows Percentage of Population that has recieved at least one Covid Vaccine
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(CONVERT(INT,vac.new_vaccinations )) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
From covid_deaths dea
Join covid_vaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
ORDER BY 2,3;




   -- Using a CTE to do a calculation on partition by in the query above
    with PopvsVac (continent, location, date, population,new_vaccinations, RollingPeopleVaccinated)
    as
    (
-- total population vs vaccinations
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(CONVERT(INT,vac.new_vaccinations)) over (partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
From covid_deaths dea
join covid_vaccinations vac
	on dea.location = vac.location 
    and dea.date = vac.date
    where dea.continent is not null
    --ORDER BY 1,2,3
    )
   select *, (RollingPeopleVaccinated/population)*100
   From PopvsVac ;
   

-- Temp table

  -- drop table if exists Percent_Population_Vaccinated      -- use this if you make any changes to the table so it updates the table and works.
create TEMPORARY TABLE  Percent_Population_Vaccinated
 (
 continent nvarchar(255),
 location nvarchar(255),
 date datetime,
 population numeric,
 new_vaccinations numeric,
 RollingPeopleVaccinated numeric
 ) ;
insert into Percent_Population_Vaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as float)) over (partition by dea.location order by dea.location,
dea.date) as RollingPeopleVaccinated
From covid_deaths dea
join covid_vaccinations vac
	on dea.location = vac.location 
    and dea.date = vac.date
    where dea.continent is not null ;
    
       select *, (RollingPeopleVaccinated/population)*100
   From Percent_Population_Vaccinated ;
   
   
   -- creating views to store as visualizations 
  
  create view TotalCases_vs_TotalDeaths_for_UK as
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from covid_deaths 
where location like '%united kingdom%'    ;



create view Total_deaths_by_continent as
select continent, sum(cast(new_deaths as float)) as TotalDeathCount
from covid_deaths 
Where continent IS NOT NULL
group by continent 
order by TotalDeathCount desc ;


create view  Totcal_Cases_vs_Population_for_UK as
select location, date, total_cases ,population, (total_cases/population)*100 as PercentagePopulationInfected
from covid_deaths 
where location like '%united kingdom%'  ;


create view Global_numbers as
SELECT  sum(new_cases) as Total_cases,
sum(CAST(new_deaths as float)) as Total_deaths,
 sum(CAST(new_deaths as float))/sum(new_cases) *100 as DeathPercentage
FROM covid_deaths
WHERE continent is not null ;

create view Total_population_vs_Vaccinations as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(cast(vac.new_vaccinations as float)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
From covid_deaths dea
Join covid_vaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null ;


