# Tableau des constats

## Chiffres avant correction

- Semgrep (local, regles JavaScript) : 18 failles
- Gitleaks (historique complet) : 217 secrets sur 21 426 commits (189 dans les tests, 28 dans le code de l'application)
- Trivy (bibliotheques) : 35
alertes
- Trivy (image Docker) : TOTAL failles (HIGH : Y, CRITICAL : Z)
## Constats

| N° | Outil | Type de faille | Fichier | Criticité | OWASP | Décision |
|---|---|---|---|---|---|---|
| 1 | Semgrep | Listage public des journaux | server.ts (l. 304) | Élevée | A01 | À corriger |
| 2 | Gitleaks | Clé privée de signature des jetons (JWT) en dur | lib/insecurity.js | Critique | A04 | À corriger |
| 3 | Gitleaks | Mot de passe en dur dans la connexion | routes/login.ts | Élevée | A07 | À corriger |
| 4 | Gitleaks | Clé privée dans le code Terraform | terraform/networking.tf | Élevée | A02 | À corriger |
| 5 | Gitleaks | Jeton CI resté dans l'historique (2014) | .travis.yml | Moyenne | A02 | Révoquer le jeton |
| 6 | Gitleaks | 189 secrets de test | test/, cypress/, *.spec.ts | Faible | — | Risque accepté (données de test) |
| 7 | Semgrep | Execution de code a distance via eval() sur le nom d'utilisateur | routes/userProfile.ts (l. 65) | Critique | A05 | A corriger (semaine 3) |
| 8 | Trivy | Bibliotheque jsonwebtoken : contournement de la verification des jetons | package-lock.json | Critique | A03 | A etudier (semaine 3) |
| 9 | Trivy | Bibliotheque marsdb : injection de commande | package-lock.json | Critique | A03 | A etudier |
| 10 | Trivy | Bibliotheque lodash : pollution de prototype | package-lock.json | Critique | A03 | A etudier |
| 11 | ZAP | En-tete Content-Security-Policy absent (risque XSS accru) | Toutes les pages | Moyenne | A02 | A corriger (semaine 3) |
| 12 | ZAP | Configuration CORS trop ouverte | Toutes les pages | Moyenne | A02 | Recommandation |
| 13 | ZAP | Dossier /ftp accessible publiquement (fichiers internes, sauvegardes) | /ftp | Elevee | A01 | A corriger |
| 14 | ZAP | En-tete Cross-Origin-Embedder-Policy absent | Toutes les pages | Faible | A02 | Risque accepte |

## Cloud (Terraform / AWS) - analyse Checkov

Avant : 11 echecs. Apres : 0 echec, 5 exceptions justifiees.

| # | Regle Checkov | Probleme | Gravite | Decision |
|---|---|---|---|---|
| C1 | CKV_AWS_24 | SSH (22) ouvert a tout Internet | Haute | Corrige : port 22 supprime |
| C2 | - | Port 3000 ouvert a tout Internet | Moyenne | Corrige : acces limite a mon IP (/32) |
| C3 | CKV_AWS_8 | Disque non chiffre | Moyenne | Corrige : encrypted = true |
| C4 | CKV_AWS_79 | IMDSv1 autorise (vol d'identifiants par SSRF) | Haute | Corrige : IMDSv2 obligatoire, hop limit 1 |
| C5 | CKV_AWS_382 | Sortie autorisee sur tous les ports | Moyenne | Corrige : sortie HTTPS (443) uniquement |
| C6 | CKV_AWS_23 | Regles du pare-feu sans description | Faible | Corrige : descriptions ajoutees |
| C7 | CKV2_AWS_12 | Pare-feu par defaut du VPC trop ouvert | Moyenne | Corrige : aws_default_security_group vide |
| C8 | CKV_AWS_135 | Disque non optimise | Faible | Corrige : ebs_optimized = true |
| C9 | CKV2_AWS_41 | Pas de role IAM sur le serveur | Faible | Corrige : role juice-ec2-ssm (Session Manager uniquement) |
| C10 | CKV2_AWS_11 | Pas de VPC Flow Logs | Moyenne | Accepte : payant, evalue en semaine 6 |
| C11 | CKV_AWS_126 | Monitoring detaille desactive | Faible | Accepte : payant, monitoring de base suffisant |
| C12 | CKV_AWS_130 / 88 | IP publique sur le serveur | Moyenne | Accepte : necessaire au test, load balancer payant |
| C13 | - | Site en HTTP (pas de HTTPS) | Moyenne | Accepte : lab, acces limite a une IP. Production : load balancer + certificat ACM |

Verification apres deploiement sur AWS : CSP presente, /ftp ferme, acces refuse depuis une autre IP.
Infrastructure detruite apres le test (terraform destroy).
Verification Session Manager : connexion sans port 22 ni cle (ssm-user), conteneur ghcr.io actif, IMDSv1 refuse (HTTP 401).
