  select * 
  from [Portfolio Project]..NashvilleHousing

  --Removing Time from SaleDate

  select SaleDateUpdated, CONVERT(Date,SaleDate)
  from [Portfolio Project]..NashvilleHousing

  ALTER table NashvilleHousing
  add SaleDateUpdated Date;

  UPDATE NashvilleHousing
  SET SaleDateUpdated=CONVERT(Date,SaleDate)


  --Populate property address data

  select *
  from [Portfolio Project]..NashvilleHousing
  where PropertyAddress is null

  select a.[UniqueID ],a.ParcelID,a.PropertyAddress,b.ParcelID,b.PropertyAddress,ISNULL(a.PropertyAddress,b.PropertyAddress)
  from [Portfolio Project]..NashvilleHousing a
  join [Portfolio Project]..NashvilleHousing b
  on a.ParcelID=b.ParcelID
  and a.[UniqueID ] <> b.[UniqueID ]
  where b.PropertyAddress is null

  update a
  set PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
  from [Portfolio Project]..NashvilleHousing a
  join [Portfolio Project]..NashvilleHousing b
  on a.ParcelID=b.ParcelID
  and a.[UniqueID ] <> b.[UniqueID ]
  where a.PropertyAddress is null

  --Breaking out Propertyaddress 

  select PropertyAddress
  from [Portfolio Project]..NashvilleHousing

  select SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1)as Address,
  SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1,LEN(PropertyAddress))as City
  from [Portfolio Project]..NashvilleHousing

  ALTER table NashvilleHousing
  add PropertyAdd Nvarchar(255);

  UPDATE NashvilleHousing
  SET PropertyAdd=SUBSTRING(PropertyAddress, 1, CHARINDEX(',',PropertyAddress) -1)

  ALTER table NashvilleHousing
  add PropertyCity Nvarchar(255);

  UPDATE NashvilleHousing
  SET PropertyCity=SUBSTRING(PropertyAddress, CHARINDEX(',',PropertyAddress) +1,LEN(PropertyAddress))

  select *
  from [Portfolio Project]..NashvilleHousing

  --Breaking out OwnerAddress

  select 
  PARSENAME(replace(Owneraddress,',','.'),3),
  PARSENAME(replace(Owneraddress,',','.'),2),
  PARSENAME(replace(Owneraddress,',','.'),1)
  from [Portfolio Project]..NashvilleHousing

  ALTER table NashvilleHousing
  add OwnerAdd Nvarchar(255);

  UPDATE NashvilleHousing
  SET OwnerAdd=PARSENAME(replace(Owneraddress,',','.'),3)

  ALTER table NashvilleHousing
  add OwnerCity Nvarchar(255);

  UPDATE NashvilleHousing
  SET OwnerCity=PARSENAME(replace(Owneraddress,',','.'),2)

  ALTER table NashvilleHousing
  add OwnerState Nvarchar(255);

  UPDATE NashvilleHousing
  SET OwnerState=PARSENAME(replace(Owneraddress,',','.'),1)

  select *
  from [Portfolio Project]..NashvilleHousing

  --Changing Y and N to Yes and No

 select soldasvacant
,case when SoldAsVacant = 'Y' Then 'Yes'
      when SoldAsVacant = 'N' Then 'No'
      else SoldAsVacant
      end
  from [Portfolio Project]..NashvilleHousing

  UPDATE NashvilleHousing
  SET SoldAsVacant=case when SoldAsVacant = 'Y' Then 'Yes'
      when SoldAsVacant = 'N' Then 'No'
      else SoldAsVacant
      end

--Removing Duplicate Rows

With RowNumCTE as(
select *,
    ROW_NUMBER() over(
    Partition by ParcelID,
                 PropertyAddress,
                 SalePrice,
                 SaleDate,
                 LegalReference
                 order by
                    UniqueID
                    ) row_num
                       
from [Portfolio Project]..NashvilleHousing
)
select *
from RowNumCTE
where row_num >1
order by PropertyAddress

delete
from RowNumCTE
where row_num >1

--Delete Unused Coloumns


  select *
  from [Portfolio Project]..NashvilleHousing

  alter table NashvilleHousing
  drop column PropertyAddress, SaleDate, OwnerAddress, TaxDistrict