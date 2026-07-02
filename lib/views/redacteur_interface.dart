import 'package:flutter/material.dart';
import 'package:manage_redacteurs/modele/redacteur.dart';
import 'package:manage_redacteurs/services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  //pour modifier
  void _ouvrirDialogueModification(Redacteur redacteur) {
  final nomController = TextEditingController(text: redacteur.nom);
  final prenomController = TextEditingController(text: redacteur.prenom);
  final emailController = TextEditingController(text: redacteur.email);

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Modifier Rédacteur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nouveau Nom'),
            ),
            TextField(
              controller: prenomController,
              decoration: const InputDecoration(labelText: 'Nouveau Prénom'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Nouvel Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              final redacteurModifie = Redacteur(
                id: redacteur.id,
                nom: nomController.text.trim(),
                prenom: prenomController.text.trim(),
                email: emailController.text.trim(),
              );
              await _dbManager.updateRedacteur(redacteurModifie);
              if (context.mounted) Navigator.pop(context);
              _chargerRedacteurs();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      );
    },
  );
}

  List<Redacteur> _redacteurs = [];

  //afficher la liste des l'ouverture

  @override
  void initState() {
  super.initState();
  _chargerRedacteurs();
}

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  //charger la base de donees 

  Future<void> _chargerRedacteurs() async {
  final liste = await _dbManager.getAllRedacteurs();
  setState(() {
    _redacteurs = liste;
  });
}


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: _nomController,
            decoration: InputDecoration(labelText: 'Nom'),
          ),
          TextField(
            controller: _prenomController,
            decoration: InputDecoration(labelText: 'Prenom'),
          ),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(labelText: 'email'),
          ),

         const  SizedBox(height: 12),

        ElevatedButton.icon(
          onPressed: _ajouterRedacteur,
          icon: const Icon(Icons.add),
          label: const Text('Ajouter un Rédacteur'),
                  ),
         
         const  SizedBox(height: 12),
         Expanded(
          child: ListView.builder(
            itemCount : _redacteurs.length,
            itemBuilder : (context, index){
              final r = _redacteurs[index];
              return Card(
                child: ListTile(
                  title: Text('${r.nom} ${r.prenom}'),
                  subtitle: Text(r.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit),
                        onPressed: () => _ouvrirDialogueModification(r),
                        ),
                      IconButton(
                         icon: Icon(Icons.delete),
                         onPressed: () => _confirmerSuppression(r),
                        ),
                    ],
                  ),
                ),
              );

            } ,
            ),
         ),
        ],
        ),
      );
  }

  //Gestion de la suppression
  void _confirmerSuppression(Redacteur redacteur) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Supprimer Rédacteur'),
        content: Text(
          'Voulez-vous vraiment supprimer ${redacteur.nom} ${redacteur.prenom} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await _dbManager.deleteRedacteur(redacteur.id!);
              if (context.mounted) Navigator.pop(context);
              _chargerRedacteurs();
            },
            child: const Text('Supprimer'),
          ),
        ],
      );
    },
  );
}
  //activation de la base de donnes

  final DatabaseManager _dbManager = DatabaseManager();

  Future<void> _ajouterRedacteur() async {
  final nom = _nomController.text.trim();
  final prenom = _prenomController.text.trim();
  final email = _emailController.text.trim();

  if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Veuillez remplir tous les champs')),
    );
    return;
  }

  await _dbManager.insertRedacteur(
    Redacteur.sansId(nom: nom, prenom: prenom, email: email),
  );

  _nomController.clear();
  _prenomController.clear();
  _emailController.clear();

  _chargerRedacteurs();
}
}
