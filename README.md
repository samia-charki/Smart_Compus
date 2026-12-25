# smart_compus : Application mobile de gestion des objets perdus et trouvés à l'université

1. Présentation de l'application : 

Smart Campus – Lost & Found est une application mobile destinée aux étudiants d’un établissement 
universitaire.
Elle permet de déclarer un objet perdu ou trouvé, de consulter les annonces publiées, de rechercher un objet et de faciliter la mise en relation entre la personne qui a perdu un objet et celle qui l’a retrouvé. L’objectif est de centraliser les déclarations dans une plateforme unique afin de simplifier la recherche et d’améliorer les chances de restitution.

2.  Problématique : 

Lorsqu’un étudiant perd un objet dans l’établissement, il peut être difficile de savoir si quelqu’un l’a retrouvé et où le récupérer. Les informations peuvent être dispersées entre les groupes de discussion, les affichages ou les demandes faites directement aux autres étudiants. Le projet propose une plateforme centralisée pour publier et consulter ces informations.

 3. Scénario nominal
     1. Une étudiante se connecte et publie une annonce pour un objet perdu.
     2. Un autre étudiant trouve un objet et publie une annonce Found.
     3. La première étudiante consulte les annonces ou effectue une recherche.
     4. Elle repère une annonce potentiellement correspondante.
     5. Les deux personnes prennent contact et vérifient la propriété de l’objet.
     6. Après restitution, l’annonce est marquée « Récupéré ».

4. instructions d'installation
   
## Instructions d'installation

Pour installer et exécuter le projet, suivre les étapes suivantes :

### 1. Prérequis
Avant de commencer, il faut installer :
- Flutter SDK
- Dart
- Visual Studio Code ou Android Studio
- Un émulateur Android ou un téléphone Android.

### 2. Récupération du projet

Cloner le dépôt GitHub :

```bash
git clone https://github.com/samia-charki/Smart_Compus.git
```

Accéder au dossier du projet :

```bash
cd Smart_Campus
```

### 3. Installation des dépendances

Exécuter la commande suivante :

```bash
flutter pub get
```

### 4. Configuration de Firebase

Configurer Firebase pour le projet et vérifier que le fichier `firebase_options.dart` est présent dans le projet.

### 5. Exécution de l'application

Connecter un téléphone Android ou démarrer un émulateur, puis exécuter :

```bash
flutter run
```


5. Structure de projet : 

smart_compus/ 
│ 
├── lib/ 
│   
├── main.dart 
├── app.dart 
 │ 
├── models/ 
 │   
├── user_model.dart 
├── lost_item_model.dart 
├── contact_model.dart 
└── report_model.dart 
├── providers/ 
 │   
├── auth_provider.dart 
├── items_provider.dart 
└── contacts_provider.dart 
├── services/ 
 │     
├── auth_service.dart 
├── firestore_service.dart   
└── storage_service.dart 
├── screens/ 
 │   
├── auth/ 
├── profile/ 
├── lost/ 
├── found/ 
├── details/ 
├── search/ 
├── contact/ 
└── report/ 
├── widgets/ 
 └── utils/ 
├── pubspec.yaml 
└── README.md 


