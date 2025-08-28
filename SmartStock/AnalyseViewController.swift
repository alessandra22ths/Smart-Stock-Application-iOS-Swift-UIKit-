//
//  AnalyseViewController.swift
//  SmartStock
//
//  Created by ANAZET ERIC BEDA on 2025-07-25.
//

import UIKit
import SafariServices

class AnalyseViewController: UIViewController {

    // MARK: - Propriétés reçues
    var nomProduit: String?
    var nutriScore: String?
    var novaGroup: Int?
    var allergenes: [String] = []
    var imageURL: String?
    var allergieUtilisateur: String?
    var codeProduit: String?

    
    @IBOutlet weak var lblNomProduit: UILabel!
    @IBOutlet weak var lblNutriscore: UILabel!
    @IBOutlet weak var lblNovaGroup: UILabel!
    @IBOutlet weak var imgProduit: UIImageView!
    
    // BLOC 2 DE SANTE
    @IBOutlet weak var grpSante: UIView!
    @IBOutlet weak var lblTitreSante: UILabel!
    @IBOutlet weak var txtInfosSante: UITextView!
    
    
    // BLOC 3
    
    @IBOutlet weak var grpProuitsAltern: UIView!
    @IBOutlet weak var lblBloc3Titre: UILabel!
    
    @IBOutlet weak var txtVueProdAltern: UITextView!
    
    

    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Masquer les blocs au démarrage
        grpSante.isHidden = true
        grpProuitsAltern.isHidden = true
        
        lblNomProduit.text = nomProduit
        lblNutriscore.text = "NutriScore : \(nutriScore ?? "-")"
        lblNovaGroup.text = "Nova : \(novaGroup ?? 0)"
                
                if let imageURL = imageURL, let url = URL(string: imageURL) {
                    URLSession.shared.dataTask(with: url) { data, _, _ in
                        DispatchQueue.main.async {
                            if let data = data, let image = UIImage(data: data) {
                                self.imgProduit.image = image
                            } else {
                                self.imgProduit.image = UIImage(systemName: "photo")
                            }
                        }
                    }.resume()
                } else {
                    imgProduit.image = UIImage(systemName: "photo")
                }

    }
    

    @IBAction func btnVoirFicheProduit(_ sender: UIButton) {
        var urlString: String? = nil
            
            if let codeProduit = codeProduit,
               !codeProduit.trimmingCharacters(in: .whitespaces).isEmpty {
                urlString = "https://world.openfoodfacts.org/product/\(codeProduit)"
            }
            
            if urlString == nil, let nom = nomProduit {
                let query = nom.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                urlString = "https://world.openfoodfacts.org/cgi/search.pl?search_terms=\(query)&search_simple=1"
            }
            
            if let urlString = urlString, let url = URL(string: urlString) {
                let safariVC = SFSafariViewController(url: url)
                present(safariVC, animated: true)
            } else {
                let alert = UIAlertController(title: "Erreur",
                                              message: "Impossible d'ouvrir la fiche produit.",
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                present(alert, animated: true)
            }

    }
    
   
    @IBAction func btnAnalyseSante(_ sender: UIButton) {
        
        grpProuitsAltern.isHidden = true
                grpSante.isHidden = false

        guard let nom = nomProduit, let allergieUser = allergieUtilisateur?.lowercased() else {
                txtInfosSante.text = "Aucun produit ou allergie fournie."
                txtInfosSante.textColor = .label
                return
            }
            
            // Utilisation d'OpenFoodFacts
            let query = nom.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            let url = URL(string: "https://world.openfoodfacts.org/cgi/search.pl?search_terms=\(query)&search_simple=1&json=1&page_size=1")!
            
            URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let products = json["products"] as? [[String: Any]],
                      let product = products.first else {
                    DispatchQueue.main.async {
                        self.txtInfosSante.text = "Impossible d’analyser ce produit."
                        self.txtInfosSante.textColor = .red
                    }
                    return
                }
                
                let allergenes = (product["allergens_tags"] as? [String]) ?? []
                let ingredients = (product["ingredients_text_fr"] as? String)?.lowercased() ?? ""
                
                var allergieTrouvee = false
                
                // Vérification dans la liste officielle
                if allergenes.contains(where: { $0.contains(allergieUser) }) {
                    allergieTrouvee = true
                }
                
                // Vérification dans les ingrédients
                if ingredients.contains(allergieUser) {
                    allergieTrouvee = true
                }
                
                // Infos nutritionnelles (optionnel)
                let calories = (product["nutriments"] as? [String: Any])?["energy-kcal_100g"] as? Double ?? 0
                let sugars = (product["nutriments"] as? [String: Any])?["sugars_100g"] as? Double ?? 0
                let salt = (product["nutriments"] as? [String: Any])?["salt_100g"] as? Double ?? 0
                
                DispatchQueue.main.async {
                    if allergieTrouvee {
                        self.txtInfosSante.text = """
                        Attention !
                        Ce produit contient votre allergène : \(allergieUser.capitalized).
                        Il est déconseillé pour vous.
                        """
                        self.txtInfosSante.textColor = .systemRed
                    } else {
                        self.txtInfosSante.text = """
                        Aucun allergène détecté pour votre profil.

                        Infos nutritionnelles (pour 100g) :
                        - Calories : \(Int(calories)) kcal
                        - Sucres : \(sugars) g
                        - Sel : \(salt) g
                        """
                        self.txtInfosSante.textColor = .systemGreen
                    }
                }
            }.resume()
    }
    
    
    @IBAction func btnVoirPlusDeConseil(_ sender: UIButton) {
        grpProuitsAltern.isHidden = false
        
        // Vérifie que le nom du produit existe avant l'appel
        guard let nom = nomProduit else {
            txtInfosSante.text = "Impossible de charger les alternatives (nom manquant)."
            txtInfosSante.textColor = .systemRed
            return
        }
        
        rechercherConseils(pour: nom)
    }
    
    func rechercherConseils(pour nomProduit: String) {
        let endpoint = URL(string: "https://trackapi.nutritionix.com/v2/search/instant?query=\(nomProduit)")!
        var request = URLRequest(url: endpoint)
        request.httpMethod = "GET"
        request.setValue("63dac7b1", forHTTPHeaderField: "x-app-id")
        request.setValue("051917cdc70eb3f2928ee3238cf487a8", forHTTPHeaderField: "x-app-key")

        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data = data,
                  let result = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let aliments = result["common"] as? [[String: Any]] else { return }

            var texteFinal = ""
            let allergieUser = self.allergieUtilisateur?.lowercased() ?? ""

            for aliment in aliments.prefix(3) {
                let nom = aliment["food_name"] as? String ?? "Inconnu"

                let sugars = aliment["nf_sugars"] as? Double ?? 0
                let fat = aliment["nf_total_fat"] as? Double ?? 0
                let sodium = aliment["nf_sodium"] as? Double ?? 0
                let protein = aliment["nf_protein"] as? Double ?? 0

                let allergenes = (aliment["tags"] as? [String])?.joined(separator: ",").lowercased() ?? ""
                let allergieTrouvee = allergenes.contains(allergieUser)

                let conseils = self.genererConseilsPersonnalises(
                    sugars: sugars,
                    fat: fat,
                    sodium: sodium,
                    protein: protein,
                    allergeneTrouve: allergieTrouvee
                )

                texteFinal += "Produit : \(nom.capitalized)\nConseils : \(conseils)\n\n"
            }

            DispatchQueue.main.async {
                self.txtVueProdAltern.text = texteFinal.isEmpty ? "Aucune alternative sûre trouvée." : texteFinal
                self.grpProuitsAltern.isHidden = false
            }
        }.resume()
    
    }
    
    func genererConseilsPersonnalises(sugars: Double, fat: Double, sodium: Double, protein: Double, allergeneTrouve: Bool) -> String {
        var conseils: [String] = []
        
        if allergeneTrouve {
            conseils.append("Contient un allergène pour vous. Évitez ce produit.")
        }
        if sugars > 15 {
            conseils.append("Très sucré, à consommer avec modération.")
        }
        if fat > 17 {
            conseils.append("Riche en matières grasses, à limiter.")
        }
        if sodium > 500 {
            conseils.append("Teneur élevée en sel, déconseillée pour l’hypertension.")
        }
        if protein < 5 {
            conseils.append("Faible en protéines, apport limité.")
        }
        if conseils.isEmpty {
            conseils.append("Produit équilibré, choix sain.")
        }
        
        return conseils.joined(separator: " ")
    }
        

           
}
