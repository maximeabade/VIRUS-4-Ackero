# **Conception d’un exécutable FUD : Analyse et Réflexions**

## **Introduction**

Dans ce projet, l'objectif est de concevoir un exécutable furtif (FUD - Fully Undetectable) en combinant plusieurs techniques d'évasion. L’approche repose sur une architecture modulaire incluant un runner, un stub exploitant le Process Environment Block (PEB), un payload chiffré et des mécanismes avancés d'anti-EDR. Nous aborderons également les dépendances, la méthodologie de test et une réflexion critique sur l’ensemble du processus.

## **Architecture du projet**

### **1. Runner**

Le runner est le point d'entrée de l'exécutable. Son rôle principal est de préparer l’environnement d’exécution et de charger le stub en minimisant les appels suspects.

- **Techniques utilisées** :
    - **Chargement dynamique de bibliothèques** :
      - Utilisation de `LoadLibraryA` et `GetProcAddress` pour récupérer dynamiquement les adresses des fonctions critiques.
      - Évite les imports explicites dans la table des importations PE, rendant l'analyse statique plus difficile.
    - **Exécution dans un thread secondaire** :
      - Utilisation de `CreateThread` pour exécuter le stub, limitant l'analyse comportementale directe du processus principal.
      - Masquage de l'activité principale pour contourner certains hooks EDR.

### **2. Stub basé sur PEB**

Le stub est responsable de la résolution d'API et du chargement du payload.

- **Techniques utilisées** :
    - **Résolution d'API via le PEB** :
      - Accès direct à la structure `_PEB_LDR_DATA` pour récupérer les adresses des fonctions critiques sans appels directs à Kernel32.dll.
      - Contournement des hooks posés par les solutions EDR sur les appels API classiques.
    - **Mapping manuel en mémoire** :
      - Allocation d’un espace exécutable via `NtAllocateVirtualMemory` (résolu via le PEB).
      - Protection de la mémoire ajustée via `NtProtectVirtualMemory` pour exécuter du code sans déclencher d'alertes.
      - Charge utile injectée et exécutée sans interaction avec le disque.

### **3. Payload**

Le payload est la charge utile exécutée après déchiffrement.

- **Techniques utilisées** :
    - **Chiffrement polymorphique XOR** :
      - Le payload est chiffré avec une clé XOR dynamique, préservant l’unicitié de chaque exécution.
      - Empêche la création de signatures statiques par les AV.
    - **Exécution Reflective PE** :
      - Le payload est chargé directement en mémoire sans passer par `LoadLibraryA`.
      - Utilisation de `VirtualProtect` pour rétablir les permissions d'exécution.

### **4. Anti-EDR**

L'anti-EDR vise à contourner les protections avancées.

- **Techniques utilisées** :
    - **Unhooking des API** :
      - Restauration des versions originales des fonctions sensibles comme `NtAllocateVirtualMemory` en réécrivant leur prologue.
    - **Détection des debuggers** :
      - Vérification des flags `BeingDebugged` et `NtGlobalFlag` pour identifier l’exécution sous un débogueur.
      - Détection des processus liés aux outils d’analyse dynamique (x64dbg, OllyDbg, etc.).
    - **Obfuscation des chaînes de caractères** :
      - Encodage XOR des chaînes sensibles, uniquement décodées au moment de l’exécution.

## **Méthodologie de test : Vérification de la furtivité**

1. **Analyse statique** : PE Studio et `strings` pour identifier les motifs suspects.
2. **Tests antivirus** : Windows Defender, Avast, etc.
3. **Exécution en sandbox** : Observation comportementale sans risque.
4. **Comparaison de signatures** : Validation du polymorphisme.
5. **Analyse mémoire** : ProcessHacker, x64dbg pour détecter les comportements suspects.

## **Forces et faiblesses de l’approche**

### **Forces**
- Chargement dynamique et exécution en mémoire pour éviter les signatures statiques.
- Unhooking et contournement des API surveillées.
- Polymorphisme du payload, rendant chaque exécution unique.

### **Faiblesses**
- L'analyse comportementale des EDR modernes peut détecter l'activité malveillante ( expliquant le 6/73 et pas forcément mieux...)
- Les mises à jour des AV introduisent de nouvelles heuristiques.
- La complexité augmente les risques d'erreurs d'implémentation.

## **Réflexion personnelle**

Ce projet a illustré la difficulté d'équilibrer furtivité et fiabilité. L'exploitation du PEB et le chiffrement dynamique se sont révélés efficaces, mais les EDR modernes nécessitent une adaptation permanente. L'intégration de techniques avancées comme l'obfuscation JIT ou l'exécution via syscalls bruts pourrait renforcer davantage la furtivité.

## **Conclusion**

La furtivité est une course perpétuelle entre attaquants et défenseurs. Ce projet montre qu'une approche modulaire et évolutive est nécessaire pour anticiper les nouvelles méthodes de détection. Le défi reste constant, mais les techniques employées offrent une base solide pour contourner les solutions de sécurité actuelles.

