class Recomendaciones
  TEXTO = 'Elija que tipo de recomendaciones quiere ver'.freeze

  BOTONES = {
    'recomendaciones_peliculas' => 'Películas',
    'recomendaciones_series' => 'Series',
    'recomendaciones_miniseries' => 'Miniseries'
  }.freeze

  def self.teclado
    kb = BOTONES.map do |callback_data, tipo|
      [Telegram::Bot::Types::InlineKeyboardButton.new(text: tipo, callback_data: callback_data)]
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: kb)
  end

  def self.mostrar_menu(bot, message)
    bot.api.send_message(chat_id: message.message.chat.id, text: TEXTO, reply_markup: teclado)
  end
end
