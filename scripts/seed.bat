@echo off
del /q kits\bank-transactions\logs\transactions.log 2>nul
del /q kits\bank-transactions\logs\auth.log 2>nul
del /q kits\bank-transactions\logs\atm.csv 2>nul
python kits\bank-transactions\generator\generate.py --batch 5000