# Windows Server Lab 01: PowerShell Bulk User Provisioning

## Overview
Manual user onboarding in Active Directory Users and Computers (ADUC) is repetitive and prone to human errors such as incorrect Organizational Unit (OU) placement, missing security groups, or inconsistent user attributes. In this lab, I built an automated PowerShell provisioning workflow on a `corp.local` Windows Server Domain Controller to onboard multiple users from an HR CSV file with built-in duplicate detection, error handling, and compliance audit logging.

## Lab Environment
* **Operating System:** Windows Server 2022 Standard Evaluation (Domain Controller)
* **Domain:** `corp.local`
* **Tools & Modules:** Windows PowerShell, Active Directory PowerShell Module (`ActiveDirectory`), Active Directory Users and Computers (ADUC)

## Key Features Implemented
* **CSV-Driven Provisioning (`new_hires.csv`):** Reads structured employee records including First Name, Last Name, SamAccountName, Department, Job Title, target OU path, and department Security Group.
* **Duplicate Account Prevention:** Queries Active Directory (`Get-ADUser`) prior to creation and skips existing usernames with a warning instead of failing or overwriting records.
* **Security & RBAC Enforcement:** Sets a standardized temporary password (`-ChangePasswordAtLogon $true`), enables accounts, places users in department OUs (`OU=IT`, `OU=HR`), and assigns role-based Global Security Groups (`GG_IT_Users`, `GG_HR_Users`).
* **Structured Error Handling & Audit Trail:** Wraps provisioning in `try/catch` blocks and exports a timestamped CSV audit report (`Onboarding_Log_20261210_153809.csv`) detailing every success, skip, or error.

## Repository Files
* [`New-ADUsersFromCSV.ps1`](./New-ADUsersFromCSV.ps1) – Main PowerShell automation script.
* [`new_hires.csv`](./new_hires.csv) – Sample HR onboarding dataset (including a deliberate duplicate record to validate safeguard logic).
* [`Onboarding_Log_20261210_153809.csv`](./Onboarding_Log_20261210_153809.csv) – Generated timestamped execution and compliance log.

## Execution & Verification
1. **Script Execution:** Ran `.\New-ADUsersFromCSV.ps1` in an elevated PowerShell console. Three new users (`s.ndlovu`, `a.patel`, `t.mokoena`) were provisioned and added to their security groups, while the duplicate `s.ndlovu` row was automatically caught and skipped.
2. **Active Directory & Log Verification:** Verified account attributes (`Department`, `Title`, `SamAccountName`) via `Get-ADUser` and confirmed accurate status entries in the exported audit CSV.

*(Add your screenshots below once uploaded to the folder)*
* `01-script-execution.png` – PowerShell console showing green creation confirmations and yellow duplicate warning.
* `02-ad-and-audit-verification.png` – `Get-ADUser` query output and generated audit log contents.
