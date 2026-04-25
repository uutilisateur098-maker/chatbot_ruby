require 'tk'
require_relative 'chatbot'

class ChatbotGUI
  def initialize
    @bot = Chatbot.new

    @root = TkRoot.new do
      title "Chatbot Intelligent"
      minsize 450, 500
    end

    create_widgets
  end

  def create_widgets
    # Zone de texte pour afficher la conversation
    @chat_history = TkText.new(@root) do
      width 50
      height 25
      state 'disabled' # Lecture seule
      wrap 'word'
      background '#f0f0f0'
      pack('padx' => 10, 'pady' => 10, 'fill' => 'both', 'expand' => true)
    end

    # Message de bienvenue
    append_text("Système", "Bienvenue ! Vous pouvez discuter avec le Chatbot.")

    # Cadre pour la saisie et le bouton en bas
    input_frame = TkFrame.new(@root) do
      pack('fill' => 'x', 'padx' => 10, 'pady' => 10)
    end

    # Champ de saisie
    @user_input = TkEntry.new(input_frame) do
      font TkFont.new('family' => 'Helvetica', 'size' => 12)
      pack('side' => 'left', 'fill' => 'x', 'expand' => true, 'padx' => [0, 10])
    end
    
    # Traitement avec la touche Entrée
    @user_input.bind('Return', proc { send_message })

    # Bouton d'envoi
    TkButton.new(input_frame) do
      text "Envoyer"
      command proc { self.parent.parent.send_message } # On gère l'appel via bindings
      pack('side' => 'right')
    end.command = proc { send_message }

    # Focus initial
    @user_input.focus
  end

  def append_text(sender, message)
    @chat_history.state = 'normal'
    @chat_history.insert('end', "#{sender}: ", "#{sender.downcase}_tag")
    @chat_history.insert('end', "#{message}\n\n")
    
    # Simple ajout de couleur pour distinguer Bot et Vous
    @chat_history.tag_configure('vous_tag', 'foreground' => 'blue', 'font' => "Helvetica 11 bold")
    @chat_history.tag_configure('bot_tag', 'foreground' => 'green', 'font' => "Helvetica 11 bold")
    @chat_history.tag_configure('système_tag', 'foreground' => 'gray', 'font' => "Helvetica 10 italic")
    
    @chat_history.see('end')
    @chat_history.state = 'disabled'
  end

  def send_message
    message = @user_input.value.strip
    return if message.empty?

    # Afficher le message utilisateur
    append_text("Vous", message)
    
    # Vider le champ de saisie
    @user_input.value = ""

    # Traiter et afficher la réponse du bot
    response = @bot.get_response(message)
    append_text("Bot", response)
  end

  def run
    Tk.mainloop
  end
end
