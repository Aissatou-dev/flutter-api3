import 'package:flutter/material.dart';
import 'package:flutter_api3/core/service/app_locale.dart';


class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  final List<Map<String, dynamic>> _nomEntreprise= [];
  //erreur peut être null, d'où le ? sur le type String
  String? erreur;
  bool estChargement = false;

  //initState est appelé une seule fois, au moment de la création du widget, avant le build
  void initState() {
    super.initState();
    _chargerNomEntreprise();
  }

  Future<void> _chargerNomEntreprise() async {
    estChargement = true;
    erreur = null;
    setState(() {});
    try {
      final resultatRecu = await ApiService.fetchAllUsers();
      print("Resultat reçu: $resultatRecu");

      _nomEntreprise.clear(); //vide la liste avant de la remplir à nouveau
      _nomEntreprise.addAll(
        resultatRecu,
      ); //ajoute tous les éléments du résultat à la liste des utilisateurs
    } catch (e) {
      print('Erreur lors du chargement des emplois: $e');
      erreur = e.toString();
    } finally {
      //finally est exécuté que l'opération réussisse ou échoue,
      estChargement = false;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Acceuil")),
      body: estChargement
          ? Center(child: CircularProgressIndicator())
          : erreur != null
          ? Center(
              child: Text(
                "Erreur: $erreur",
                style: TextStyle(color: Colors.red, fontSize: 25),
              ),
            )
          : RefreshIndicator(
            onRefresh: _chargerNomEntreprise,
            child: ListView.builder(
              //physics: const AlwaysScrollableScrollPhysics(),//
              physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, i) {
                  return Card(
                    child: ListTile(
                      leading: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color.fromARGB(255, 221, 149, 142),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundImage: NetworkImage(
                            "http://i.pravatar.cc/150?u=${_nomEntreprise[i]['id']}",
                          ),
                        ),
                      ),
                      title: Text("${_nomEntreprise[i]['nomEntreprise']}"),
                      subtitle: Text("${_nomEntreprise[i]['logoEntreprise']}"),
                    ),
                  );
                },
                //recupéer la taille du tableau
                itemCount: _nomEntreprise.length,
              ),
          ),
    );
  }
}