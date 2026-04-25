require 'json'
require_relative 'api/joke_api'

class Chatbot
  attr_reader :knowledge

  def initialize(file_path = 'knowledge_base.json')
    @file_path = file_path
    load_knowledge
  end

  def load_knowledge
    if File.exist?(@file_path)
      file_content = File.read(@file_path)
      @knowledge = JSON.parse(file_content)
    else
      @knowledge = { "exact_matches" => {}, "keywords" => {} }
    end
  rescue JSON::ParserError
    @knowledge = { "exact_matches" => {}, "keywords" => {} }
  end

  def save_knowledge
    File.open(@file_path, 'w') do |file|
      file.write(JSON.pretty_generate(@knowledge))
    end
  end

  def get_response(user_input)
    user_input = user_input.to_s.strip
    return "" if user_input.empty?

    # 1. Vérification de la commande d'apprentissage
    # Exemple : apprends "ton nom" = "RubyBot"
    if user_input.match(/apprends\s+"(.+?)"\s*=\s*"(.+?)"/i)
      phrase = $1.downcase.strip
      reponse = $2.strip
      learn(phrase, reponse)
      return "J'ai bien appris que pour '#{phrase}', je dois répondre '#{reponse}'."
    end

    # Normalisation pour la recherche (minuscule, on enlève les accents si besoin, mais ici juste downcase)
    normalized_input = user_input.downcase

    # 2. Vérification des appels d'API (mot-clé "blague")
    if normalized_input.include?("blague")
      return JokeAPI.get_random_joke
    end

    # 3. Vérification des correspondances exactes
    if @knowledge["exact_matches"].key?(normalized_input)
      return @knowledge["exact_matches"][normalized_input]
    end

    # 4. Vérification par mots-clés
    @knowledge["keywords"].each do |keyword, response|
      if normalized_input.include?(keyword.downcase)
        return response
      end
    end

    # 5. Réponse par défaut
    "Je ne comprends pas. Vous pouvez m'apprendre en tapant : apprends \"votre phrase\" = \"ma réponse\""
  end

  private

  def learn(phrase, response)
    @knowledge["exact_matches"][phrase] = response
    save_knowledge
  end
end
