require 'telegram/bot'

class Lista
  TEXTO_BOTON = 'Agregar a mi lista'.freeze

  def self.teclado(id_contenido)
    boton = Telegram::Bot::Types::InlineKeyboardButton.new(
      text: TEXTO_BOTON,
      callback_data: "lista:agregar:#{id_contenido}"
    )

    Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: [[boton]])
  end
end
