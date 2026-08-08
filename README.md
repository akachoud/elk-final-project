Bien sûr — voici le `README.md` proprement structuré et prêt à copier-coller dans ton projet.

# Data Pipeline ELK - Bank Transactions Platform

## 1. Architecture Diagram

```text
[Generator / seed.bat]
        │
        ▼
[Logstash Pipeline] ──── (Malformed lines) ────► [Elasticsearch: bank-transactions-dead-letter]
        │
        │
   (Structured logs)
        │
        ▼
[Elasticsearch Indices] ◄── (Explicit Mappings)
(transactions, auth, atm)
        │
        ▼
[Kibana Dashboard & Alerting]
        │
        └──► (Alert Rule on Dead-Letter Queue)
```

---

## 2. How to Run

To run the complete pipeline on a fresh machine, execute the following two commands from the root directory.

### 1. Start the stack

```bash
docker compose up -d
```

### 2. Seed / Generate data

```bash
./scripts/seed.bat
```

---

## 3. Dashboard Answers — Business Questions

### Panel 1: Global Volume & Success/Failure

**Analysis:**
Permet de visualiser le volume total des opérations ainsi que le ratio entre les transactions réussies (`SUCCESS`) et échouées (`FAILED`). La majorité du trafic est constituée de transactions traitées avec succès.

### Panel 2: Card Presence — Card Present vs Card Not Present

**Analysis:**
Répartition des transactions selon le mode de paiement. Les transactions `Card Not Present` (achats en ligne / e-commerce) représentent une part importante du volume global par rapport aux paiements de proximité.

### Panel 3: Transaction Volume by City

**Analysis:**
Classement des villes générant le plus de volume financier et de requêtes. Les grandes métropoles concentrent la majorité des opérations bancaires.

### Panel 4: Ingestion Errors & Dead-Letter Queue

**Analysis:**
Suivi strict des lignes malformées ou rejetées lors de l'ingestion (~2 % du trafic). La présence de documents dans cet index confirme qu'aucune donnée n'est perdue sans visibilité.

### Panel 5: Connection Origin & Geolocation — Countries

**Analysis:**
Cartographie des IP clientes via l'enrichissement GeoIP. La grande majorité des connexions provient du pays d'origine de la banque, avec quelques accès distants à surveiller.

### Panel 6: Temporal Evolution & Anomaly Detection

**Analysis — The Anomaly:**
Le graphique montre une stabilité du trafic suivie d'une variation anormale (un pic brutal ou une chute soudaine de trafic), matérialisant l'incident injecté par le générateur sur la plateforme bancaire.

### Panel 7: ATM Operations Distribution

**Analysis:**
Distribution des opérations de retraits et dépôts sur le réseau de guichets automatiques, permettant d'identifier l'usage quotidien des terminaux physiques.

### Panel 8: Global Status & Transaction Types

**Analysis:**
Vue synthétique croisant les types de transactions (virements, paiements, retraits) avec leurs statuts afin de détecter d'éventuels taux d'échec anormaux sur un canal spécifique.

---

## 4. Choices & Trade-offs

### Grok vs Dissect

**Grok** a été choisi dans le pipeline Logstash pour gérer l'hétérogénéité des 3 sources de logs et valider les formats via des expressions régulières.

Ce choix garantit :

* un découpage précis des champs facultatifs ;
* une validation des formats entrants ;
* une capture systématique des lignes corrompues ;
* une redirection des événements invalides vers le canal d'erreur / Dead-Letter Queue.

---

### Index Layout & Dead-Letter Queue

L'architecture sépare les données métier :

* `bank-transactions-transactions-*`
* `bank-transactions-auth-*`
* `bank-transactions-atm-*`

de l'index de rejet :

* `bank-transactions-dead-letter`

Cette séparation permet d'éviter de polluer les tableaux de bord métiers avec des données invalides, tout en respectant l'exigence de **non-perte de données (no silent data loss)**.

Les événements rejetés restent ainsi accessibles pour analyse, diagnostic et éventuelle correction.

---

### Explicit Mappings

Des mappings explicites ont été définis dans Elasticsearch afin d'éviter les problèmes liés au **dynamic mapping** et de garantir des types cohérents pour les différents champs.

Les principaux types utilisés sont :

* `keyword` pour les identifiants, codes d'erreur et statuts ;
* `date` pour le champ `@timestamp`, représentant l'horodatage exact de l'événement et non celui de l'ingestion ;
* `float` / `long` pour les montants (`amount`) afin de permettre les agrégations financières telles que `Sum` et `Average` ;
* `geo_point` pour les données de géolocalisation issues de l'enrichissement GeoIP.

Cette approche permet d'assurer la cohérence des données et d'optimiser leur exploitation dans Kibana.

---

### Alert Threshold

Une règle d'alerte est configurée pour se déclencher dès que le nombre de documents présents dans l'index :

```text
bank-transactions-dead-letter
```

devient supérieur à `0` :

```text
count > 0
```

Cela permet de détecter immédiatement toute ligne rejetée ou donnée corrompue lors de l'ingestion et de déclencher une investigation.

L'objectif est d'assurer une **visibilité immédiate sur les erreurs d'ingestion** et d'éviter toute perte silencieuse de données.

Tu peux le copier directement dans ton fichier `README.md`.
