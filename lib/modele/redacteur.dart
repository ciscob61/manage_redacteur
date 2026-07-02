


class Redacteur {

    //les attributs de la class redacteur
    int ? id;
    String nom, prenom, email;

    //constructeur avec id
    Redacteur({this.id, required this.nom, required this.prenom, required this.email});

    //Constructeur nomme
    Redacteur.sansId({required this.nom, required this.prenom, required this.email});

    //creation de map qui permet de transformer la class en map
    Map<String, dynamic> toMap(){
        //toMap()
        return {
            'id' : id,
            'nom' : nom,
            'prenom' : prenom,
            'email' : email,
        };

    }

    //creer un utilisateur a partir de Map

    factory Redacteur.fromMap(Map<String, dynamic> map){

        return Redacteur(
            id : map['id'],
            nom : map['nom'],
            prenom : map['prenom'],
            email : map['prenom'],
        );
    }

}