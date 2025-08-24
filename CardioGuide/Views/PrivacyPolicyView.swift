import SwiftUI

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Datenschutzerklärung")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 10)
                
                Group {
                    Section {
                        Text("1. Datenverarbeitung")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("CardioGuide ist eine Offline-App, die Ihre Daten lokal auf Ihrem Gerät speichert. Wir sammeln, übertragen oder speichern keine persönlichen Daten auf externen Servern.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("2. Lokale Datenspeicherung")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Alle Ihre persönlichen Daten wie Favoriten, Notizen, Bewertungen und Lernfortschritte werden ausschließlich lokal auf Ihrem Gerät gespeichert. Diese Daten verlassen niemals Ihr Gerät.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("3. Keine Datenübertragung")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("CardioGuide überträgt keine Daten an externe Server oder Drittanbieter. Die App funktioniert vollständig offline und benötigt keine Internetverbindung.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("4. Medizinische Inhalte")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Die in der App enthaltenen medizinischen Informationen dienen ausschließlich Bildungszwecken und ersetzen nicht die professionelle medizinische Beratung, Diagnose oder Behandlung.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("5. Datensicherheit")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Ihre Daten sind durch die Sicherheitsmaßnahmen Ihres Geräts geschützt. Wir empfehlen, Ihr Gerät mit einem Passcode oder biometrischen Verfahren zu sichern.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("6. Änderungen der Datenschutzerklärung")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Wir behalten uns vor, diese Datenschutzerklärung zu aktualisieren. Änderungen werden über App-Updates kommuniziert.")
                            .font(.body)
                    }
                    
                    Section {
                        Text("7. Kontakt")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Bei Fragen zum Datenschutz kontaktieren Sie uns über die App-Store-Bewertungen oder die angegebenen Kontaktdaten.")
                            .font(.body)
                    }
                }
                
                Spacer(minLength: 50)
                
                Text("Stand: Januar 2024")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 20)
            }
            .padding()
        }
        .navigationTitle("Datenschutz")
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
}
