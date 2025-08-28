//
//  RechercherProduitViewController.swift
//  SmartStock
//
//  Created by ANAZET ERIC BEDA on 2025-07-25.
//

import UIKit

class RechercherProduitViewController: UIViewController {
    
    @IBOutlet weak var txtCodBar: UITextField!
    @IBOutlet weak var txtNomProduit: UITextField!
    @IBOutlet weak var txtAllergie: UITextField!
    
    @IBOutlet weak var lblAfficherNomProduit: UILabel!
    @IBOutlet weak var lblAfficherMarque: UILabel!
    @IBOutlet weak var lblAfficherPaysProduction: UILabel!
    @IBOutlet weak var imgProduit: UIImageView!
    
    @IBOutlet weak var grpVue: UIView!
    
    
  
    
    var dernierProduit:[String:Any] = [:]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        grpVue.isHidden = true
        lblAfficherMarque.text = ""
        lblAfficherPaysProduction.text = ""
        lblAfficherMarque.text = ""
        lblAfficherNomProduit.text = ""
    }
    
    
    @IBAction func btnRechercherProduit(_ sender: UIButton) {
        let codeBarres = txtCodBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let nomRecherche = txtNomProduit.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        var urlString = ""
        
        // Vérifier qu'au moins un champ est rempli
        if !codeBarres.isEmpty {
            urlString = "https://world.openfoodfacts.org/api/v0/product/\(codeBarres).json"
        } else if !nomRecherche.isEmpty {
            let query = nomRecherche.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            urlString = "https://world.openfoodfacts.org/cgi/search.pl?search_terms=\(query)&search_simple=1&json=1"
        } else {
            afficherAlerte(titre: "Erreur", message: "Veuillez saisir un code-barres ou un nom de produit.")
            return
        }
        
        guard let url = URL(string: urlString) else {
            afficherAlerte(titre: "Erreur", message: "URL invalide.")
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.afficherAlerte(titre: "Erreur réseau", message: error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    self.afficherAlerte(titre: "Erreur", message: "Aucune donnée reçue.")
                    return
                }
                
                do {
                    let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
                    var produit: [String: Any]?
                    
                    if !codeBarres.isEmpty {
                        produit = json?["product"] as? [String: Any]
                    } else if let produits = json?["products"] as? [[String: Any]] {
                        produit = produits.first
                    }
                    
                    guard let infos = produit else {
                        self.afficherAlerte(titre: "Introuvable", message: "Produit non trouvé.")
                        return
                    }
                    
                    // Remplir les labels
                    self.lblAfficherNomProduit.text = infos["product_name_fr"] as? String ?? "Nom inconnu"
                    self.lblAfficherMarque.text = infos["brands"] as? String ?? "Marque inconnue"
                    self.lblAfficherPaysProduction.text = infos["countries"] as? String ?? "Pays inconnu"
                    
                    // Charger l'image si elle existe
                    if let imageUrlStr = infos["image_front_url"] as? String,
                       let imageUrl = URL(string: imageUrlStr) {
                        self.chargerImageDepuis(url: imageUrl)
                    } else {
                        self.imgProduit.image = UIImage(systemName: "photo") // Icône système si pas d'image
                    }
                    self.dernierProduit = infos
                    // Afficher la vue de résultats
                    self.grpVue.isHidden = false
                    
                } catch {
                    self.afficherAlerte(titre: "Erreur JSON", message: error.localizedDescription)
                }
            }
        }.resume()
        
        
        
    }
    
    
    func chargerImageDepuis(url: URL) {
        URLSession.shared.dataTask(with: url) { data, _, _ in
            DispatchQueue.main.async {
                if let data = data {
                    self.imgProduit.image = UIImage(data: data)
                } else {
                    self.imgProduit.image = UIImage(systemName: "photo")
                }
            }
        }.resume()
    }
    
    func afficherAlerte(titre: String, message: String) {
        let alerte = UIAlertController(title: titre, message: message, preferredStyle: .alert)
        alerte.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alerte, animated: true)
    }
    
    
    
    @IBAction func btnEffacerRecherche(_ sender: UIButton) {
        grpVue.isHidden = true
        lblAfficherMarque.text = ""
        lblAfficherPaysProduction.text = ""
        imgProduit.isHidden = true
        lblAfficherNomProduit.text = ""
        txtAllergie.text = ""
        txtCodBar.text = ""
        txtNomProduit.text = ""
    }
    
    
    @IBAction func btnAnalyser(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let analyseVC = storyboard.instantiateViewController(withIdentifier: "AnalyseViewController") as? AnalyseViewController {
                
                analyseVC.nomProduit = lblAfficherNomProduit.text
                analyseVC.nutriScore = dernierProduit["nutriscore_grade"] as? String
                analyseVC.novaGroup = dernierProduit["nova_group"] as? Int
                analyseVC.allergenes = (dernierProduit["allergens_tags"] as? [String]) ?? []
                analyseVC.imageURL = dernierProduit["image_front_url"] as? String
                analyseVC.allergieUtilisateur = txtAllergie.text
                analyseVC.codeProduit = txtCodBar.text
                self.navigationController?.pushViewController(analyseVC, animated: true)
            }
    }
    
    @IBAction func btnMenu(_ sender: UIButton) {
        
        let menu = UIAlertController(title: "Menu", message: nil, preferredStyle: .actionSheet)

            let actionProfil = UIAlertAction(title: "Profil", style: .default) { _ in
                self.allerVersProfil()
            }

            let actionDeconnexion = UIAlertAction(title: "Déconnexion", style: .destructive) { _ in
                self.confirmerDeconnexion()
            }

            let actionAnnuler = UIAlertAction(title: "Annuler", style: .cancel)

            menu.addAction(actionProfil)
            menu.addAction(actionDeconnexion)
            menu.addAction(actionAnnuler)

            // Compatibilité iPad (obligatoire pour éviter crash)
            if let popover = menu.popoverPresentationController {
                popover.sourceView = sender
                popover.sourceRect = sender.bounds
                popover.permittedArrowDirections = .any
            }

            self.present(menu, animated: true)

        
    }
    
    
    func allerVersProfil() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let profilVC = storyboard.instantiateViewController(withIdentifier: "ProfilUtilisateurViewController")
        self.navigationController?.pushViewController(profilVC, animated: true)
    }
    
    func confirmerDeconnexion() {
        let alerte = UIAlertController(title: "Déconnexion", message: "Voulez-vous vous déconnecter ?", preferredStyle: .alert)
        
        let oui = UIAlertAction(title: "Oui", style: .destructive) { _ in
            UserDefaults.standard.removeObject(forKey: "session_nom")
            UserDefaults.standard.removeObject(forKey: "session_motDePasse")
            UserDefaults.standard.set(false, forKey: "session_souvenir")
            
            self.retourAccueil()
        }
        
        let non = UIAlertAction(title: "Non", style: .cancel, handler: nil)
        
        alerte.addAction(oui)
        alerte.addAction(non)
        
        self.present(alerte, animated: true)
    }
    
    func retourAccueil() {
        if let accueilVC = storyboard?.instantiateViewController(withIdentifier: "ConnexionViewController") {
            accueilVC.modalPresentationStyle = .fullScreen
            self.present(accueilVC, animated: true)
        }
        
        
    }
    
    
}
