require 'spec_helper'
require_relative '../app/recomendaciones'

describe Recomendaciones do
  let(:botones) { described_class.teclado.inline_keyboard.flatten }

  it 'se muestran los botones para recomendar peliculas, series y miniseries' do
    expect(botones.size).to eq(3)
    assert_existen_botones
  end

  describe '.procesar' do
    let(:api) { double('api', send_message: nil) } # rubocop:disable RSpec/VerifiedDoubles
    let(:bot) { instance_double(Telegram::Bot::Client, api: api) }

    it 'procesa pedido de recomendaciones' do
      allow(described_class).to receive(:obtener_recomendaciones).and_return(resultado)
      expect(api).to receive(:send_message).with(
        chat_id: 141_733_544, text: 'Recomendaciones de peliculas:', reply_markup: teclado_esperado
      )

      described_class.procesar(bot, callback)
    end

    it 'muestra un mensaje de error si el sistema no puede obtener recomendaciones' do
      allow(described_class).to receive(:obtener_recomendaciones).and_raise(ErrorRespuestaApi)

      expect(api).to receive(:send_message).with(chat_id: 141_733_544, text: described_class::MENSAJE_ERROR)

      described_class.procesar(bot, callback)
    end

    def callback
      instance_double(Telegram::Bot::Types::CallbackQuery, data: 'recomendaciones_peliculas', message: mensaje)
    end

    def mensaje
      instance_double(Telegram::Bot::Types::Message,
                      chat: instance_double(Telegram::Bot::Types::Chat, id: 141_733_544))
    end

    def resultado
      RecomendacionesPorGusto.new('Matrix', 'Interstellar', 'Dungeons And Dragons')
    end

    def teclado_esperado
      Telegram::Bot::Types::InlineKeyboardMarkup.new(
        inline_keyboard: [
          [boton('Matrix', 'recomendacion:mas_likeada')],
          [boton('Interstellar', 'recomendacion:mas_vista_decada')],
          [boton('Dungeons And Dragons', 'recomendacion:mas_novedosa')]
        ]
      )
    end

    def boton(texto, callback_data)
      Telegram::Bot::Types::InlineKeyboardButton.new(text: texto, callback_data: callback_data)
    end
  end

  def assert_existen_botones
    expect(botones.map { |boton| [boton.text, boton.callback_data] }).to eq([
                                                                              %w[Películas recomendaciones_peliculas],
                                                                              %w[Series recomendaciones_series],
                                                                              %w[Miniseries recomendaciones_miniseries]
                                                                            ])
  end
end
