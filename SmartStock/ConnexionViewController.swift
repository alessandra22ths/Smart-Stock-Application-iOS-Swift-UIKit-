//
//  ConnexionViewController.swift
//  SmartStock
//
//  Created by ANAZET ERIC BEDA on 2025-07-21.
//
import CryptoKit
import CoreData
import UIKit


class ConnexionViewController: UIViewController {
    
    @IBOutlet weak var txtNom: UITextField!
    @IBOutlet weak var txtMotDePasse: UITextField!
    @IBOutlet weak var lblMsg: UILabel!
    @IBOutlet weak var switchSeSouvenirDeMoi: UISwitch!
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let quitterButton = UIBarButtonItem(title: "Quitter", style: .plain, target: self, action: #selector(quitterPageConnexion))
        self.navigationItem.leftBarButtonItem = quitterButton
        
        
        // Pré-remplir si l’utilisateur a coché “Se souvenir de moi”
        let souvenir = UserDefaults.standard.bool(forKey: "session_souvenir")
        if souvenir {
            txtNom.text = UserDefaults.standard.string(forKey: "session_nom")
            txtMotDePasse.text = UserDefaults.standard.string(forKey: "session_motDePasse")
            switchSeSouvenirDeMoi.isOn = true
        }
        else{
            // a coder
        }
        
    }
    @objc func quitterPageConnexion() {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func btnQuitter(_ sender: UIBarButtonItem) {
        self.dismiss(animated: true, completion: nil)
        
    }
    
    
    @IBAction func btnValider(_ sender: UIButton) {
        guard let nom = txtNom.text,
              
              let motDePasse = txtMotDePasse.text,
              !nom.isEmpty,
              !motDePasse.isEmpty else {
            lblMsg.text = "Tous les champs sont requis."
            lblMsg.textColor = .red
            return
            
        }
        if verifierIdentifiants(nom: nom,  motDePasse: motDePasse) {
            lblMsg.text = "Connexion réussie, Bienvenue !"
            lblMsg.textColor = .systemGreen
            // Sauvegarde session
            UserDefaults.standard.set(nom, forKey: "session_nom")
            UserDefaults.standard.set(motDePasse, forKey: "session_motDePasse")
            
            // Sauvegarde mot de passe SI switch activé
            if switchSeSouvenirDeMoi.isOn {
                UserDefaults.standard.set(motDePasse, forKey: "session_motDePasse")
                UserDefaults.standard.set(true, forKey: "session_souvenir")
            } else {
                // Supprimer l'ancien mot de passe s'il existait
                UserDefaults.standard.removeObject(forKey: "session_motDePasse")
                UserDefaults.standard.set(false, forKey: "session_souvenir")
            }
            
            // Redirection vers la page d'accueil
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let rechercheVC = storyboard.instantiateViewController(withIdentifier: "RechercherProduitViewController") as? RechercherProduitViewController {
                let navController = UINavigationController(rootViewController: rechercheVC)
                navController.modalPresentationStyle = .fullScreen
                self.present(navController, animated: true, completion: nil)
                
            } else {
                lblMsg.text = "Identifiants incorrects."
                lblMsg.textColor = .red
            }
        }
        
        
        func verifierIdentifiants(nom: String, motDePasse: String) -> Bool {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return false }
            let context = appDelegate.persistentContainer.viewContext

            let motDePasseHash = hashMotDePasse(motDePasse)
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "Utilisateur")
            fetchRequest.predicate = NSPredicate(format: "nom == %@ AND motDePasse == %@", nom, motDePasseHash)

            do {
                let resultats = try context.fetch(fetchRequest)
                return resultats.count > 0
            } catch {
                return false
            }
        }
        
        func hashMotDePasse(_ motDePasse: String) -> String {
            let data = Data(motDePasse.utf8)
            let hashed = SHA256.hash(data: data)
            return hashed.compactMap { String(format: "%02hhx", $0) }.joined()
        }
        
        
        
        
        
    }
    
}
