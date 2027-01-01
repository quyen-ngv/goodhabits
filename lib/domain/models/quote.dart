import 'package:flutter/foundation.dart';

/// A saying shown on the pause screen while the user decides whether to
/// open the app after all.
@immutable
class Quote {
  const Quote(this.text, [this.author]);

  final String text;

  /// Who said it, or the kind of saying it is. Null when neither is known.
  final String? author;

  /// The saying on one line, for places that only take plain text.
  String get line => author == null ? '“$text”' : '“$text” — $author';
}

/// Sayings for [languageCode], in English when there are none for it.
///
/// Each language has its own: a proverb belongs to the people who use it,
/// so the lists are not translations of each other. Only the few sayings
/// with a known author appear in every language.
List<Quote> quotesFor(String languageCode) =>
    _quotes[languageCode] ?? _quotes['en']!;

const _quotes = <String, List<Quote>>{
  'en': [
    Quote(
      'It is not that we have a short time to live, but that we waste a '
          'lot of it.',
      'Seneca',
    ),
    Quote(
      'How we spend our days is, of course, how we spend our lives.',
      'Annie Dillard',
    ),
    Quote('Lost time is never found again.', 'Benjamin Franklin'),
    Quote('You may delay, but time will not.', 'Benjamin Franklin'),
    Quote('Little strokes fell great oaks.', 'Benjamin Franklin'),
    Quote('A journey of a thousand miles begins with a single step.', 'Laozi'),
    Quote('Slow and steady wins the race.', 'Aesop, The Tortoise and the Hare'),
    Quote(
      'Little by little does the trick.',
      'Aesop, The Crow and the Pitcher',
    ),
    Quote(
      'It is not enough to be busy; so are the ants. The question is: what '
          'are we busy about?',
      'Henry David Thoreau',
    ),
    Quote(
      'The best time to plant a tree was twenty years ago. The second best '
          'time is now.',
      'Proverb',
    ),
    Quote('Never put off till tomorrow what you can do today.', 'Proverb'),
    Quote('Well begun is half done.', 'Proverb'),
  ],
  'vi': [
    Quote('Có công mài sắt, có ngày nên kim.', 'Tục ngữ'),
    Quote('Kiến tha lâu cũng đầy tổ.', 'Tục ngữ'),
    Quote('Việc hôm nay chớ để ngày mai.', 'Tục ngữ'),
    Quote('Nước chảy đá mòn.', 'Tục ngữ'),
    Quote('Năng nhặt chặt bị.', 'Tục ngữ'),
    Quote('Tích tiểu thành đại.', 'Tục ngữ'),
    Quote('Dục tốc bất đạt.', 'Tục ngữ'),
    Quote('Thì giờ là vàng bạc.', 'Tục ngữ'),
    Quote('Chớ thấy sóng cả mà ngã tay chèo.', 'Tục ngữ'),
    Quote(
      'Thời gian thấm thoắt thoi đưa, nó đi đi mãi có chờ đợi ai.',
      'Ca dao',
    ),
    Quote(
      'Một năm khởi đầu từ mùa xuân. Một đời khởi đầu từ tuổi trẻ.',
      'Hồ Chí Minh',
    ),
    Quote('Hành trình vạn dặm bắt đầu từ một bước chân.', 'Lão Tử'),
    Quote(
      'Không phải ta có ít thời gian, mà là ta lãng phí quá nhiều.',
      'Seneca',
    ),
    Quote('Chậm mà chắc sẽ thắng cuộc đua.', 'Ngụ ngôn Aesop, Rùa và Thỏ'),
  ],
  'de': [
    Quote(
      'Was du heute kannst besorgen, das verschiebe nicht auf morgen.',
      'Sprichwort',
    ),
    Quote('Steter Tropfen höhlt den Stein.', 'Sprichwort'),
    Quote('Morgenstund hat Gold im Mund.', 'Sprichwort'),
    Quote('Aller Anfang ist schwer.', 'Sprichwort'),
    Quote('Übung macht den Meister.', 'Sprichwort'),
    Quote('Gut Ding will Weile haben.', 'Sprichwort'),
    Quote('In der Ruhe liegt die Kraft.', 'Sprichwort'),
    Quote('Wer rastet, der rostet.', 'Sprichwort'),
    Quote(
      'Es ist nicht wenig Zeit, die wir haben, sondern es ist viel Zeit, '
          'die wir nicht nutzen.',
      'Seneca',
    ),
    Quote(
      'Auch eine Reise von tausend Meilen beginnt mit dem ersten Schritt.',
      'Laotse',
    ),
    Quote(
      'Langsam, aber stetig gewinnt man das Rennen.',
      'Äsop, Die Schildkröte und der Hase',
    ),
    Quote('Verlorene Zeit findet man nie wieder.', 'Benjamin Franklin'),
  ],
  'es': [
    Quote('No dejes para mañana lo que puedas hacer hoy.', 'Refrán'),
    Quote('Poco a poco se va lejos.', 'Refrán'),
    Quote('El tiempo es oro.', 'Refrán'),
    Quote('A quien madruga, Dios le ayuda.', 'Refrán'),
    Quote('Más vale tarde que nunca.', 'Refrán'),
    Quote('El que algo quiere, algo le cuesta.', 'Refrán'),
    Quote('Zamora no se ganó en una hora.', 'Refrán'),
    Quote('Querer es poder.', 'Refrán'),
    Quote('No es que tengamos poco tiempo, sino que perdemos mucho.', 'Séneca'),
    Quote('Un viaje de mil millas comienza con un solo paso.', 'Lao-Tse'),
    Quote(
      'Lento pero seguro se gana la carrera.',
      'Esopo, La liebre y la tortuga',
    ),
    Quote('El tiempo perdido no se recupera jamás.', 'Benjamin Franklin'),
  ],
  'fr': [
    Quote(
      "Il ne faut pas remettre au lendemain ce qu'on peut faire le jour "
          'même.',
      'Proverbe',
    ),
    Quote("Petit à petit, l'oiseau fait son nid.", 'Proverbe'),
    Quote(
      'Rien ne sert de courir ; il faut partir à point.',
      'Jean de La Fontaine, Le Lièvre et la Tortue',
    ),
    Quote(
      'Patience et longueur de temps font plus que force ni que rage.',
      'Jean de La Fontaine, Le Lion et le Rat',
    ),
    Quote('Le temps perdu ne se rattrape jamais.', 'Proverbe'),
    Quote("Paris ne s'est pas fait en un jour.", 'Proverbe'),
    Quote("Vouloir, c'est pouvoir.", 'Proverbe'),
    Quote("C'est en forgeant qu'on devient forgeron.", 'Proverbe'),
    Quote('Mieux vaut tard que jamais.', 'Proverbe'),
    Quote("À cœur vaillant rien d'impossible.", 'Proverbe'),
    Quote(
      "Ce n'est pas que nous ayons peu de temps, c'est que nous en "
          'perdons beaucoup.',
      'Sénèque',
    ),
    Quote(
      'Un voyage de mille lieues commence toujours par un premier pas.',
      'Lao Tseu',
    ),
  ],
};
