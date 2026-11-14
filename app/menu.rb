require 'telegram/bot'

class Menu
  TEXTO = 'Elegi una de las siguientes opciones'.freeze

  BOTONES = {
    'menu_novedades' => 'Novedades'
    # 'menu_recomendaciones' => 'Recomendaciones',
    # 'menu_mi_lista' => 'Mi Lista'
  }.freeze

  def self.teclado
    botones = BOTONES.map do |callback_data, texto|
      [
        Telegram::Bot::Types::InlineKeyboardButton.new(
          text: texto,
          callback_data: callback_data
        )
      ]
    end

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: botones)
  end

  def self.procesar(bot, message)
    bot.api.send_message(
      chat_id: message.chat.id,
      text: TEXTO,
      reply_markup: teclado
    )
  end
end
