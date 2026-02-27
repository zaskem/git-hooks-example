#!/bin/bash
repodir=$(pwd)
declare -A FILELIST
if [[ "prd" = "$1" ]];
then
  FILELIST[$repodir/includes/app_conf.php]=$repodir/includes/app_conf.php.prd
  FILELIST[$repodir/includes/header.php]=$repodir/includes/header.php.prd
else # Assume dev by default
  FILELIST[$repodir/includes/app_conf.php]=$repodir/includes/app_conf.php.dev
  FILELIST[$repodir/includes/header.php]=$repodir/includes/header.php.dev
fi

for K in "${!FILELIST[@]}"
do
  echo "    ${FILELIST[$K]} --> $K";
  cp "${FILELIST[$K]}" "$K";
done;
