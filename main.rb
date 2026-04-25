require_relative 'gui'

begin
  puts "Démarrage du Chatbot GUI......."
  app = ChatbotGUI.new
  app.run
rescue LoadError => e
  puts "Erreur : Impossible de charger Tk. #{e.message}"
  puts "Veuillez vérifier que les dépendances Tk sont installées sur votre système."
rescue StandardError => e
  puts "Erreur inattendue : #{e.message}"
  puts e.backtrace
end
