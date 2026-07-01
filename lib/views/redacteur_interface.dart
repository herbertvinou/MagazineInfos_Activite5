import 'package:flutter/material.dart';
import '../modele/redacteur.dart';
import '../services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final emailController = TextEditingController();

  List<Redacteur> redacteurs = [];

  @override
  void initState() {
    super.initState();
    chargerRedacteurs();
  }

  Future<void> chargerRedacteurs() async {
    redacteurs = await DatabaseManager.instance.getAllRedacteurs();
    setState(() {});
  }

  Future<void> ajouterRedacteur() async {
    if (nomController.text.isEmpty ||
        prenomController.text.isEmpty ||
        emailController.text.isEmpty) {
      return;
    }

    Redacteur r = Redacteur(
      nom: nomController.text,
      prenom: prenomController.text,
      email: emailController.text,
    );

    await DatabaseManager.instance.insertRedacteur(r);

    nomController.clear();
    prenomController.clear();
    emailController.clear();

    chargerRedacteurs();
  }

  void modifierRedacteur(Redacteur r) {
    TextEditingController nom =
    TextEditingController(text: r.nom);
    TextEditingController prenom =
    TextEditingController(text: r.prenom);
    TextEditingController email =
    TextEditingController(text: r.email);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          title: const Text("Modifier Rédacteur"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nom,
                decoration: const InputDecoration(
                  labelText: "Nom",
                ),
              ),
              TextField(
                controller: prenom,
                decoration: const InputDecoration(
                  labelText: "Prénom",
                ),
              ),
              TextField(
                controller: email,
                decoration: const InputDecoration(
                  labelText: "Email",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Annuler"),
            ),
            TextButton(
              onPressed: () async {
                Redacteur nouveau = Redacteur(
                  id: r.id,
                  nom: nom.text,
                  prenom: prenom.text,
                  email: email.text,
                );

                await DatabaseManager.instance
                    .updateRedacteur(nouveau);

                Navigator.pop(context);
                chargerRedacteurs();
              },
              child: const Text("Enregistrer"),
            ),
          ],
        );
      },
    );
  }

  void supprimerRedacteur(int id,String nom,String prenom) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          title: Text("Confirmation"),
          content: Text(
            "Voulez-vous vraiment supprimer le rédacteur: $nom $prenom avec l'identifiant $id ?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Annuler"),
            ),
            TextButton(
              /*
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),*/
              onPressed: () async {
                await DatabaseManager.instance
                    .deleteRedacteur(id);

                Navigator.pop(context);
                chargerRedacteurs();
              },
              child: const Text("Supprimer",),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF1E63),
        centerTitle: true,
        title: const Text(
          "Gestion des rédacteurs",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 10),
            child: Icon(
              Icons.search,
              color: Colors.white,
            ),
          )
        ],
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        ),
      ),
      // Remplacement de la Column directe par un ListView global
      // ou en séparant le formulaire pour qu'il soit scrollable
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // On isole la partie formulaire dans un CustomScrollView ou on permet au haut de défiler
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: [
                  TextField(
                    controller: nomController,
                    decoration: const InputDecoration(labelText: "Nom"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: prenomController,
                    decoration: const InputDecoration(labelText: "Prénom"),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email"),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: ajouterRedacteur,
                      icon: const Icon(Icons.add),
                      label: const Text("Ajouter un Rédacteur"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF1E63),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Section Liste des rédacteurs intégrée proprement
                  redacteurs.isEmpty
                      ? const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(
                      child: Text(
                        "Aucun rédacteur",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                      : ListView.builder(
                    physics: const NeverScrollableScrollPhysics(), // Évite le conflit de scroll
                    shrinkWrap: true, // Permet à la liste de prendre uniquement la place nécessaire
                    itemCount: redacteurs.length,
                    itemBuilder: (context, index) {
                      Redacteur r = redacteurs[index];
                      return ListTile(
                        title: Text("${r.nom} ${r.prenom}"),
                        subtitle: Text(r.email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => supprimerRedacteur(r.id!,r.nom!,r.prenom!),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => modifierRedacteur(r),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


























