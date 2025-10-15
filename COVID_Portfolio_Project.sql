
select *
from PortrfolioProject..CovidDeaths$
where continent is not null
order by 3,4;

--select *
--from PortrfolioProject..CovidVaccinations$
--order by 3,4;

--Select data tha we are going to use

select location, date, total_cases, new_cases,total_deaths, population
from PortrfolioProject..CovidDeaths$
order by 1,2;

--Looking at total cases vs total deaths
--shows likilihood of dying from COVID in United States

select location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from PortrfolioProject..CovidDeaths$
where location like '%states%'

--Looking at total cases vs population
--Shows what percentage of population got COVID in United States

select location, date, total_cases,population, (total_cases/population)*100 as Percentofpopulationinfected
from PortrfolioProject..CovidDeaths$
where location like '%states%'
order by 1,2;

--Looking at Countries with highest infection rate compared to population

select location,population, Max(total_cases) as HighestinfectionCount, Max((total_cases/population))*100 as  Percentofpopulationinfected
from PortrfolioProject..CovidDeaths$
Group by location,population
order by Percentofpopulationinfected DESC;

--Showing countries with highest death count per population 

select location, Max(cast(total_deaths as int)) as Totaldeathcount
from PortrfolioProject..CovidDeaths$
where continent is not null
Group by location
order by Totaldeathcount DESC;

--Showing by continent

select continent, Max(cast(total_deaths as int)) as Totaldeathcount
from PortrfolioProject..CovidDeaths$
where continent is not null
Group by continent
order by Totaldeathcount DESC;

--Showing continents with highest death counts per polplation

select continent, Max(cast(total_deaths as int)) as Totaldeathcount
from PortrfolioProject..CovidDeaths$
where continent is not null
Group by continent
order by Totaldeathcount DESC;

--GLOBAL NUMBERS

select   SUM(new_cases) as totalcases, SUM(cast(new_deaths as int)) as totaldeaths,SUM(cast(new_deaths as int))/Sum(new_cases)*100 as Deathpercentage
from PortrfolioProject..CovidDeaths$
--where location like '%states%'
where continent is not null
order by 1,2;


--COVID VACCINATIONS

select*
from PortrfolioProject..CovidVaccinations$
;

--Looking at total population vs vaccination 

Select*
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date;

--Looking at total population vs vaccination 

select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2,3;


select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum (cast (vac.new_vaccinations as int )) over (partition by dea.location order by dea.location, dea.date) as rollingpeoplevaccinated
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2,3;


--Use CTE

WITH popvsvac (continent, location, date , population, new_vaccinations, rollingpeoplevaccinated)
as 
(select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum (cast (vac.new_vaccinations as int )) over (partition by dea.location order by dea.location, dea.date) as rollingpeoplevaccinated
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
)
select*, (rollingpeoplevaccinated/population)*100 as percentage
from popvsvac

--TEMP TABLE
DROP TABLE IF EXISTS #percentpopulationvaccinated

Create table #percentpopulationvaccinated
(
continent nvarchar(255),
location nvarchar (255),
date datetime,
population numeric,
new_vaccinations numeric,
rollingpeoplevaccinated numeric
)
Insert into #percentpopulationvaccinated
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum (cast (vac.new_vaccinations as int )) over (partition by dea.location order by dea.location, dea.date) as rollingpeoplevaccinated
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null

select*, (rollingpeoplevaccinated/population)*100 as percentage
from #percentpopulationvaccinated



--Creating View to use later for visualization

CREATE VIEW percentpopulationvaccinated AS 
select dea.continent, dea.location, dea.date, dea.population,vac.new_vaccinations, sum (cast (vac.new_vaccinations as int )) over (partition by dea.location order by dea.location, dea.date) as rollingpeoplevaccinated
from PortrfolioProject..CovidDeaths$ dea
join PortrfolioProject..CovidVaccinations$ vac 
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
;
