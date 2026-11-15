require 'telegram/bot'

class Bienvenida
  TEXTO = "¡Bienvenido a FiuFlix!\nPara utilizar las funcionalidades, primero necesitás registrarte.\nCrea tu cuenta para empezar.".freeze

  def self.teclado
    boton = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: 'Registrarme',
      callback_data: 'iniciar_registro'
    )

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [[boton]])
  end

  def self.procesar(bot, message)
    bot.api.send_message(
      chat_id: message.chat.id,
      text: TEXTO,
      reply_markup: teclado
    )
  end
end
