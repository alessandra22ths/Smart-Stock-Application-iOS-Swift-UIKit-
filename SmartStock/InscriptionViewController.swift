//
//  InscriptionViewController.swift
//  SmartStock
//
//  Created by ANAZET ERIC BEDA on 2025-07-21.
//

import UIKit

// pour hacher le mot de passe
 import CryptoKit

import CoreData

class InscriptionViewController: UIViewController {

    @IBOutlet weak var txtNom: UITextField!
    @IBOutlet weak var txtMotDePasse: UITextField!
    @IBOutlet weak var txtConfirmerMotDePasse: UITextField!
    @IBOutlet weak var lblMessage: UILabel!
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // mettre le focus sur le txtEntreprise
        lblMessage.text = ""
        txtMotDePasse.text = ""
        txtConfirmerMotDePasse.text = ""
        
        
    }
    
    @IBAction func btnCreerCompte(_ sender: UIButton) {
        let nom = txtNom.text ?? ""
        let motDePasse = txtMotDePasse.text ?? ""
        let confirmation = txtConfirmerMotDePasse.text ?? ""

        // Vérification des champs vides
        guard !nom.isEmpty,
            !motDePasse.isEmpty,
              !confirmation.isEmpty else {
            lblMessage.text = "Tous les champs sont obligatoires."
            lblMessage.textColor = .red
            return // STOP ici si un champ est vide
            }

            // Vérification des mots de passe
            guard motDePasse == confirmation else {
                lblMessage.text = "Les mots de passe ne correspondent pas."
                lblMessage.textColor = .red
                return // STOP ici si les mots de passe ne correspondent pas
            }

            let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

            // Vérifier si un utilisateur avec ce nom existe deja
            let fetchRequest: NSFetchRequest<Utilisateur> = Utilisateur.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "nom ==[c] %@", nom)

            do {
                let resultats = try context.fetch(fetchRequest)
                if !resultats.isEmpty {
                    lblMessage.text = "Un utilisateur avec ce nom existe déjà ."
                    lblMessage.textColor = .red
                    return // STOP ici si doublon
                }

                // Si tout est bon, on continue
                let motDePasseHache = hashMotDePasse(motDePasse)
                let newUser = Utilisateur(context: context)
                newUser.nom = nom
                newUser.motDePasse = motDePasseHache

                try context.save()

                //  Seulement après un save réussi
                lblMessage.text = "Inscription réussie pour \(nom)"
                lblMessage.textColor = .systemGreen

                if let storyboard = self.storyboard {
                    let connexionVC = storyboard.instantiateViewController(withIdentifier: "ConnexionViewController") as! ConnexionViewController
                    connexionVC.modalPresentationStyle = .fullScreen
                    self.present(connexionVC, animated: true, completion: nil)
                }

            } catch {
                lblMessage.text = "Erreur lors de l'enregistrement."
                lblMessage.textColor = .red
            }
    }
    
    
    @IBAction func btnEffacer(_ sender: UIButton) {
        
        // Effacer tous es champs avec un message d'alert
        
    let alerte = UIAlertController(title: "Confirmation",message: "Voulez-vous vraiment effacer tous les champs ?",preferredStyle: .alert)

        // Bouton Annuler
        alerte.addAction(UIAlertAction(title: "Annuler", style: .cancel, handler: nil))

        // Bouton Oui (efface les champs)
        alerte.addAction(UIAlertAction(title: "Oui", style: .destructive, handler: { _ in
            
            self.txtMotDePasse.text = ""
            self.txtConfirmerMotDePasse.text = ""
            self.lblMessage.text = ""
        }))

        self.present(alerte, animated: true, completion: nil)
    }
    
    func hashMotDePasse(_ motDePasse: String) -> String {
        let Data = Data(motDePasse.utf8)
        let hashed = SHA256.hash(data: Data)
        return hashed.compactMap { String(format: "%02hhx", $0) }.joined()
    }
    
    
 
   
    

}
