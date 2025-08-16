#!/bin/bash

# Execution du script python pour generer le shellcode encrypter
python3 shellcode.py

x86_64-w64-mingw32-windres icon.rc -O coff -o icon.res

# Compilation du fichier en un exécutable Windows nommé MaxSecurity.exe
x86_64-w64-mingw32-gcc -o executable.exe main.c icon.res -mwindows -s -Wl,--gc-sections -fno-ident -fno-asynchronous-unwind-tables -fno-stack-protector

# Vérification si la compilation a réussi
if [ $? -eq 0 ]; then
    echo "Compilation réussie : executable.exe créé avec succès."
else
    echo "Erreur lors de la compilation."
    exit 1
fi
