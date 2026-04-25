require 'net/http'
require 'json'

module JokeAPI
  def self.get_random_joke
    url = URI("https://official-joke-api.appspot.com/random_joke")
    begin
      response = Net::HTTP.get(url)
      data = JSON.parse(response)
      "#{data['setup']} ... #{data['punchline']}"
    rescue StandardError => e
      "Désolé, je n'ai pas pu récupérer de blague pour le moment. (Erreur: #{e.message})"
    end
  end
end
