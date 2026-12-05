-- shows the data
select*
From Nashville_Cleaning_Data

-- Correcting a Data Format

select SaleDateConverted, CONVERT(date,SaleDate)
From Nashville_Cleaning_Data


Alter Table Nashville_Cleaning_Data
Add SaleDateConverted Date;

update Nashville_Cleaning_Data
set SaleDateConverted = CONVERT(date,SaleDate)

-- Populating Property Address

Select *
From Nashville_Cleaning_Data
order by ParcelID 


-- This shows if there is NULLS in PropertyAddress then shows another column with an address that is going to populate it
Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress,b.PropertyAddress)
From Nashville_Cleaning_Data a
JOIN Nashville_Cleaning_Data b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
Where a.PropertyAddress is null

-- This updates the PropertyAddress by filling in those NULLS with the information from the new column 
set PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
From Nashville_Cleaning_Data a
JOIN Nashville_Cleaning_Data b
	on a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
	Where a.PropertyAddress is null


	-- splitting address into seperate columns ( state,city,address)
	-- Shows PropertyAddress then splits the city by the comma and removes it.
	select PropertyAddress
	From Nashville_Cleaning_Data

	select
	SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1 ) as Address
	, SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1 , LEN(PropertyAddress))as Address
	From Nashville_Cleaning_Data



-- Creates 2 columns, First one shows the Address called PropertySplitAddress while the second one shows the City and is called PropertySplitCity.
Alter Table Nashville_Cleaning_Data
Add PropertySplitAddress Nvarchar(255);

update Nashville_Cleaning_Data
set PropertySplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1 ) 


Alter Table Nashville_Cleaning_Data
Add PropertySplitCity Nvarchar(255);

update Nashville_Cleaning_Data
set PropertySplitCity = SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1 , LEN(PropertyAddress))

select *
From Nashville_Cleaning_Data



-- This is another wasy to seperate the Address into seperate columns (instead of using substring)
select OwnerAddress
From Nashville_Cleaning_Data

select
PARSENAME(REPLACE(OwnerAddress,',','.'),3) 
,PARSENAME(REPLACE(OwnerAddress,',','.'),2)
,PARSENAME(REPLACE(OwnerAddress,',','.'),1) 
From Nashville_Cleaning_Data

-- Again creates 3 columns this time splitting the Address,city and state but for the ownersAddress.
Alter Table Nashville_Cleaning_Data
Add OwnerSplitAddress Nvarchar(255);

update Nashville_Cleaning_Data
set OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress,',','.'),3) 


Alter Table Nashville_Cleaning_Data
Add OwnerSplitCity Nvarchar(255);

update Nashville_Cleaning_Data
set OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress,',','.'),2) 


Alter Table Nashville_Cleaning_Data
Add OwnerSplitState Nvarchar(255);

update Nashville_Cleaning_Data
set OwnerSplitState = PARSENAME(REPLACE(OwnerAddress,',','.'),1) 

select *
From Nashville_Cleaning_Data


-- Checks SoldAsVacant by how many (y,n,Yes and no)
select DISTINCT(SoldAsVacant), count(SoldAsVacant)
From Nashville_Cleaning_Data
group by SoldAsVacant
order by 2

-- Creates a case expression that changes the y,n to yes,no
SELECT SoldAsVacant
,CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	  WHEN SoldAsVacant = 'N' THEN 'No'
	  ELSE SoldAsVacant
	  END
FROM Nashville_Cleaning_Data

--updates the case expression into SoldAsVacant removing Y&N only leaving Yes&No
UPDATE Nashville_Cleaning_Data
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
	  WHEN SoldAsVacant = 'N' THEN 'No'
	  ELSE SoldAsVacant
	  END



	  -- Removing Duplicates
	  -- Created a CTE checking if there is a 2 in the row_num then removing them
WITH RowNumCTE AS(
select *,
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID,PropertyAddress,SalePrice,SaleDate,LegalReference
		         ORDER BY
					UniqueID
					) row_num

From Nashville_Cleaning_Data
-- ORDER BY ParcelID
)
-- DELETE
SELECT *
FROM RowNumCTE
WHERE row_num > 1
-- ORDER BY PropertyAddress

-- Delete Unused Columns

select *
From Nashville_Cleaning_Data

ALTER TABLE Nashville_Cleaning_Data
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress

ALTER TABLE Nashville_Cleaning_Data
DROP COLUMN SaleDate