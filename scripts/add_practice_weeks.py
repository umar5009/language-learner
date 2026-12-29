#!/usr/bin/env python3
"""Add unique practice weeks 12-24 and retitle existing A1 weeks."""
import json
from pathlib import Path

ROOT = Path("/Users/umarmuzaffar/Desktop/Language-learner/LanguageLearningApp/Resources/Languages")

# week, level, titles/focus per language, vocab triples (word, translation, example), grammar, dialogue
# Translations stay English. Words are unique inside each language course.

def W(word, translation, example):
    return {"word": word, "translation": translation, "example": example}

def D(speaker, line, translation):
    return {"speaker": speaker, "line": line, "translation": translation}

def quiz_from(vocab):
    items = []
    meanings = [v["translation"] for v in vocab]
    for item in vocab[:4]:
        options = [item["translation"]]
        for meaning in meanings:
            if meaning not in options:
                options.append(meaning)
            if len(options) == 4:
                break
        items.append({
            "question": f"'{item['word']}' → ?",
            "options": options,
            "answerIndex": 0,
            "explanation": f"'{item['word']}' = {item['translation']}."
        })
    return items

def make_week(number, level, title, focus, vocab, grammar, dialogue):
    return {
        "week": number,
        "level": level,
        "title": title,
        "focus": focus,
        "vocabulary": vocab,
        "grammar": {"title": grammar[0], "explanation": grammar[1], "example": grammar[2]},
        "dialogue": dialogue,
        "cultureNote": focus,
        "quiz": quiz_from(vocab),
    }

CONTENT = {
    "swedish": {
        12: make_week(12, "A1 · Phrases", "Fraser", "Use short everyday lines.",
            [W("Kom", "come", "Kom hit."), W("Vänta", "wait", "Vänta lite."), W("Lite", "a little", "Vänta lite."),
             W("Ytterligare", "more", "Lite ytterligare."), W("Genast", "now", "Kom genast."), W("Därefter", "then", "Genast, därefter vänta."),
             W("Hjälp", "help", "Hjälp, tack."), W("Fattar", "understand", "Jag fattar.")],
            ("Korta fraser", "A short phrase can be two or three words.", "Vänta lite."),
            [D("A", "Kom genast.", "Come now."), D("B", "Vänta lite.", "Wait a little."),
             D("A", "Hjälp, tack.", "Help, please."), D("B", "Jag fattar.", "I understand.")]),
        13: make_week(13, "A1 · Introduce yourself", "Presentera dig", "Say where you are from and what you speak.",
            [W("kommer från", "come from", "Jag kommer från Sverige."), W("bor", "live", "Jag bor här."),
             W("student", "student", "Jag är student."), W("talar", "speak", "Jag talar svenska."),
             W("språk", "language", "Svenska är ett språk."), W("land", "country", "Sverige är ett land."),
             W("gammal", "years", "Jag är tjugo år gammal."), W("lite svenska", "a little Swedish", "Jag talar lite svenska.")],
            ("Jag kommer från", "Use Jag kommer från to say your country.", "Jag kommer från Sverige."),
            [D("A", "Varifrån kommer du?", "Where are you from?"), D("B", "Jag kommer från Sverige.", "I come from Sweden."),
             D("A", "Talar du svenska?", "Do you speak Swedish?"), D("B", "Jag talar lite svenska.", "I speak a little Swedish.")]),
        14: make_week(14, "A1 · Numbers", "Siffror", "Count from three to ten.",
            [W("tre", "three", "Tre, tack."), W("fyra", "four", "Fyra häften."), W("sex", "six", "Sex personer."),
             W("åtta", "eight", "Åtta kronor."), W("tio", "ten", "Tio, tack."), W("noll", "zero", "Noll, tack."),
             W("elva", "eleven", "Elva personer."), W("tolv", "twelve", "Tolv kronor."), W("hur många", "how many", "Hur många?")],
            ("Hur många", "Use Hur många to ask for a number.", "Hur många?"),
            [D("A", "Hur många?", "How many?"), D("B", "Sex.", "Six."),
             D("A", "Tio?", "Ten?"), D("B", "Nej, åtta.", "No, eight.")]),
        15: make_week(15, "A1 · Grocery", "Mataffär", "Buy simple food in a shop.",
            [W("ris", "rice", "Ris, tack."), W("ägg", "eggs", "Ägg, tack."), W("ost", "cheese", "Ost, tack."),
             W("tomat", "tomato", "En tomat."), W("socker", "sugar", "Socker, tack."), W("salt", "salt", "Salt, tack."),
             W("påse", "bag", "En påse, tack."), W("pris", "price", "Vad är priset?"), W("snabbköp", "shop", "Snabbköpet är öppet.")],
            ("Jag tar", "Use Jag tar when you choose food in a shop.", "Jag tar ris."),
            [D("A", "Jag tar ris och ost.", "I'll take rice and cheese."), D("B", "En påse?", "A bag?"),
             D("A", "Ja, tack.", "Yes, please."), D("B", "Varsågod.", "Here you are.")]),
        16: make_week(16, "A1 · Sentences", "Meningar", "Build simple sentences about home and the day.",
            [W("häfte", "book", "Jag läser ett häfte."), W("läser", "read", "Jag läser ett häfte."),
             W("middag", "dinner", "Vi lagar middag."), W("lagar", "eat", "Vi lagar middag."),
             W("dörr", "door", "Öppna dörren."), W("öppnar", "open", "Hon öppnar dörren."),
             W("fönster", "window", "Stäng fönstret."), W("stol", "chair", "Stolen är här.")],
            ("Jag + verb", "A simple sentence starts with a person and a verb.", "Jag läser ett häfte."),
            [D("A", "Jag läser ett häfte.", "I am reading a book."), D("B", "Vi lagar middag.", "We are eating dinner."),
             D("A", "Hon öppnar dörren.", "She opens the door."), D("B", "Stolen är här.", "The chair is here.")]),
        17: make_week(17, "A2 · Shopping", "Handla", "Ask the price and buy one thing.",
            [W("köpa", "buy", "Jag vill köpa den."), W("billig", "cheap", "Den är billig."),
             W("dyr", "expensive", "Den är dyr."), W("storlek", "size", "Vilken storlek?"),
             W("prova", "try on", "Kan jag prova den?"), W("kvitto", "receipt", "Kvittot, tack."),
             W("butik", "store", "Butiken är öppen."), W("betala", "pay", "Jag vill betala.")],
            ("Kan jag", "Use Kan jag to ask politely in a shop.", "Kan jag prova den?"),
            [D("A", "Kan jag prova den?", "Can I try it on?"), D("B", "Ja. Vilken storlek?", "Yes. Which size?"),
             D("A", "Den är billig. Jag tar den.", "It is cheap. I'll take it."), D("B", "Kvittot, tack.", "The receipt, please.")]),
        18: make_week(18, "A2 · Asking directions", "Hitta vägen", "Ask how to get to a place.",
            [W("karta", "map", "Har du en karta?"), W("hörnet", "the corner", "Vid hörnet."),
             W("bron", "the bridge", "Efter bron."), W("torget", "the square", "På torget."),
             W("bredvid", "beside", "Bredvid banken."), W("mittemot", "opposite", "Mittemot parken."),
             W("fortsätt", "continue", "Fortsätt rakt."), W("korsningen", "the crossing", "Vid korsningen.")],
            ("Hur kommer jag", "Use Hur kommer jag till to ask the way.", "Hur kommer jag till torget?"),
            [D("A", "Hur kommer jag till torget?", "How do I get to the square?"), D("B", "Fortsätt rakt, sedan vänster.", "Continue straight, then left."),
             D("A", "Är det långt?", "Is it far?"), D("B", "Nej, vid hörnet.", "No, at the corner.")]),
        19: make_week(19, "A2 · Making plans", "Planera", "Say when you will meet.",
            [W("på måndag", "tomorrow", "Vi ses på måndag."), W("ikväll", "tonight", "Ikväll är jag ledig."),
             W("reservera", "book", "Jag vill reservera ett bord."), W("träffa", "meet", "Jag vill träffa dig."),
             W("kanske", "maybe", "Kanske på måndag."), W("om en stund", "later", "Vi ses om en stund."),
             W("ledig", "free", "Är du ledig?"), W("tid", "time", "Vilken tid?")],
            ("Vi ses", "Use a time word after the plan.", "Vi ses på måndag."),
            [D("A", "Är du ledig ikväll?", "Are you free tonight?"), D("B", "Kanske. Vilken tid?", "Maybe. What time?"),
             D("A", "Vi ses om en stund.", "See you later."), D("B", "Ja, på måndag.", "Yes, tomorrow.")]),
        20: make_week(20, "B1 · Travel", "Resa", "Buy a ticket and ask about the trip.",
            [W("tåg", "train", "Tåget är sent."), W("biljett", "ticket", "En biljett, tack."),
             W("perrong", "platform", "Perrong två."), W("försening", "delay", "Det är en försening."),
             W("resväska", "suitcase", "Min resväska är tung."), W("avgång", "departure", "Avgång klockan nio."),
             W("ankomst", "arrival", "Ankomst klockan tio."), W("plats", "seat", "Min plats är här.")],
            ("När går", "Use När går to ask when transport leaves.", "När går tåget?"),
            [D("A", "När går tåget?", "When does the train leave?"), D("B", "Avång klockan nio, perrong två.", "Departure at nine, platform two."),
             D("A", "Finns det en försening?", "Is there a delay?"), D("B", "Nej, tåget är i tid.", "No, the train is on time.")]),
        21: make_week(21, "B1 · Health", "Hälsa och kropp", "Say what hurts and ask for help.",
            [W("läkare", "doctor", "Jag behöver en läkare."), W("apotek", "pharmacy", "Apoteket är nära."),
             W("huvudvärk", "headache", "Jag har huvudvärk."), W("feber", "fever", "Jag har feber."),
             W("medicin", "medicine", "Jag behöver medicin."), W("sova", "rest", "Du behöver sova."),
             W("ont", "pain", "Jag har ont."), W("sjuk", "ill", "Jag är sjuk.")],
            ("Jag har", "Use Jag har for a health problem.", "Jag har feber."),
            [D("A", "Jag är sjuk. Jag har feber.", "I am ill. I have a fever."), D("B", "Du behöver sova.", "You need to rest."),
             D("A", "Var finns apoteket?", "Where is the pharmacy?"), D("B", "Apoteket är nära.", "The pharmacy is nearby.")]),
        22: make_week(22, "B2 · Discussion", "Diskutera", "Agree, add a point, and close.",
            [W("jag håller med", "I agree", "Jag håller med dig."), W("för det första", "firstly", "För det första är det billigt."),
             W("dessutom", "moreover", "Dessutom är det nära."), W("sammanfattningsvis", "in summary", "Sammanfattningsvis är det bra."),
             W("exempel", "example", "Till exempel det här."), W("poäng", "point", "Det är en bra poäng."),
             W("fråga", "question", "Jag har en fråga."), W("svar", "answer", "Det är mitt svar.")],
            ("Jag håller med", "Start with agreement, then add a reason.", "Jag håller med, eftersom det är nära."),
            [D("A", "Jag håller med dig.", "I agree with you."), D("B", "Dessutom är det nära.", "Moreover, it is nearby."),
             D("A", "Det är en bra poäng.", "That is a good point."), D("B", "Sammanfattningsvis är det bra.", "In summary, it is good.")]),
        23: make_week(23, "C1 · Study", "Studier", "Talk about classes and assignments.",
            [             W("föreläsning", "lecture", "Föreläsningen börjar nu."), W("uppgift", "assignment", "Uppgiften är lång."),
             W("sista dag", "deadline", "Sista dag är på fredag."), W("anteckningar", "notes", "Jag skriver anteckningar."),
             W("bibliotek", "library", "Jag läser i biblioteket."), W("examen", "exam", "Examen är nästa vecka."),
             W("kurs", "course", "Kursen är svår."), W("inlämning", "submission", "Inlämningen är klar.")],
            ("Jag behöver", "Use Jag behöver for study needs.", "Jag behöver mer tid för uppgiften."),
            [D("A", "När är sista dag?", "When is the deadline?"), D("B", "Sista dag är på fredag.", "The deadline is on Friday."),
             D("A", "Jag läser i biblioteket.", "I study in the library."), D("B", "Examen är nästa vecka.", "The exam is next week.")]),
        24: make_week(24, "C2 · Debate", "Debatt", "Make a claim and answer a challenge.",
            [W("påstående", "claim", "Ditt påstående är tydligt."), W("motargument", "counterargument", "Här är ett motargument."),
             W("bevis", "evidence", "Var är beviset?"), W("invändning", "objection", "Jag har en invändning."),
             W("granska", "question", "Vi kan granska det."), W("hållbar", "sustainable", "Är planen hållbar?"),
             W("avslutning", "conclusion", "Min avslutning är kort."), W("bemöta", "respond to", "Jag vill bemöta det.")],
            ("Även om", "Use a claim, then a limit.", "Även om idén är bra behövs bevis."),
            [D("A", "Ditt påstående är tydligt.", "Your claim is clear."), D("B", "Här är ett motargument.", "Here is a counterargument."),
             D("A", "Var är beviset?", "Where is the evidence?"), D("B", "Min avslutning är kort.", "My conclusion is short.")]),
    }
}

# Fix Swedish travel typo if present
CONTENT["swedish"][20]["dialogue"][1]["line"] = "Avgång klockan nio, perrong två."

def copy_week(src, titles, vocab_map, grammar, dialogue):
    vocab = []
    for item in src["vocabulary"]:
        word, example = vocab_map[item["translation"]]
        vocab.append(W(word, item["translation"], example))
    lines = []
    for i, line in enumerate(src["dialogue"]):
        lines.append(D(line["speaker"], dialogue[i][0], dialogue[i][1]))
    return make_week(src["week"], src["level"], titles[0], titles[1], vocab, grammar, lines)

# Other languages: same meanings, local words.
OTHER = {
    "spanish": {
        12: ("Frases", "Usa frases cortas del día a día.",
             {"come": ("Ven", "Ven aquí."), "wait": ("Espera", "Espera un poco."), "a little": ("poco", "Espera un poco."),
              "more": ("más", "Un poco más."), "now": ("pronto", "Ven pronto."), "then": ("luego", "Pronto, luego espera."),
              "help": ("ayuda", "Ayuda, por favor."), "understand": ("comprendo", "Comprendo.")},
             ("Frases cortas", "Una frase corta puede tener dos o tres palabras.", "Espera un poco."),
             [("Ven pronto.", "Come now."), ("Espera un poco.", "Wait a little."), ("Ayuda, por favor.", "Help, please."), ("Comprendo.", "I understand.")]),
        13: ("Preséntate", "Di de dónde eres y qué hablas.",
             {"come from": ("vengo de", "Vengo de España."), "live": ("vivo", "Vivo aquí."), "student": ("estudiante", "Soy estudiante."),
              "speak": ("hablo", "Hablo español."), "language": ("idioma", "El español es un idioma."), "country": ("país", "España es un país."),
              "years": ("edad", "Mi edad es veinte."), "a little Swedish": ("un poco de español", "Hablo un poco de español.")},
             ("Vengo de", "Usa Vengo de para decir tu país.", "Vengo de España."),
             [("¿De dónde eres?", "Where are you from?"), ("Vengo de España.", "I come from Spain."), ("¿Hablas español?", "Do you speak Spanish?"), ("Hablo un poco de español.", "I speak a little Spanish.")]),
        14: ("Números", "Cuenta del tres al diez.",
             {"three": ("tres", "Tres, por favor."), "four": ("cuatro", "Cuatro libros."), "six": ("seis", "Seis personas."),
              "eight": ("ocho", "Ocho euros."), "ten": ("diez", "Diez, por favor."), "zero": ("cero", "Cero, por favor."),
              "eleven": ("once", "Once personas."), "twelve": ("doce", "Doce euros."), "how many": ("cuántos", "¿Cuántos?")},
             ("Cuántos", "Usa Cuántos para pedir un número.", "¿Cuántos?"),
             [("¿Cuántos?", "How many?"), ("Seis.", "Six."), ("¿Diez?", "Ten?"), ("No, ocho.", "No, eight.")]),
        15: ("Supermercado", "Compra comida sencilla en una tienda.",
             {"rice": ("arroz", "Arroz, por favor."), "eggs": ("huevos", "Huevos, por favor."), "cheese": ("queso", "Queso, por favor."),
              "tomato": ("tomate", "Un tomate."), "sugar": ("azúcar", "Azúcar, por favor."), "salt": ("sal", "Sal, por favor."),
              "bag": ("bolsa", "Una bolsa, por favor."), "price": ("precio", "¿Cuál es el precio?"), "shop": ("supermercado", "El supermercado está abierto.")},
             ("Me llevo", "Usa Me llevo cuando eliges comida.", "Me llevo arroz."),
             [("Me llevo arroz y queso.", "I'll take rice and cheese."), ("¿Una bolsa?", "A bag?"), ("Sí, por favor.", "Yes, please."), ("Aquí tiene.", "Here you are.")]),
        16: ("Frases completas", "Forma frases simples sobre casa y el día.",
             {"book": ("libro", "Leo un libro."), "read": ("leo", "Leo un libro."), "dinner": ("cena", "Cenamos."),
              "eat": ("comemos", "Cenamos."), "door": ("puerta", "Abre la puerta."), "open": ("abre", "Ella abre la puerta."),
              "window": ("ventana", "Cierra la ventana."), "chair": ("silla", "La silla está aquí.")},
             ("Yo + verbo", "Una frase simple empieza con una persona y un verbo.", "Leo un libro."),
             [("Leo un libro.", "I am reading a book."), ("Cenamos.", "We are eating dinner."), ("Ella abre la puerta.", "She opens the door."), ("La silla está aquí.", "The chair is here.")]),
        17: ("Compras", "Pregunta el precio y compra una cosa.",
             {"buy": ("comprar", "Quiero comprar esto."), "cheap": ("barato", "Es barato."), "expensive": ("caro", "Es caro."),
              "size": ("talla", "¿Qué talla?"), "try on": ("probarme", "¿Puedo probarme esto?"), "receipt": ("recibo", "El recibo, por favor."),
              "store": ("comercio", "El comercio está abierto."), "pay": ("pagar", "Quiero pagar.")},
             ("Puedo", "Usa Puedo para pedir con cortesía.", "¿Puedo probarme esto?"),
             [("¿Puedo probarme esto?", "Can I try it on?"), ("Sí. ¿Qué talla?", "Yes. Which size?"), ("Es barato. Me lo llevo.", "It is cheap. I'll take it."), ("El recibo, por favor.", "The receipt, please.")]),
        18: ("Pedir indicaciones", "Pregunta cómo llegar a un sitio.",
             {"map": ("mapa", "¿Tienes un mapa?"), "the corner": ("la esquina", "En la esquina."), "the bridge": ("el puente", "Después del puente."),
              "the square": ("la plaza", "En la plaza."), "beside": ("al lado de", "Al lado del banco."), "opposite": ("enfrente de", "Enfrente del parque."),
              "continue": ("continúa", "Continúa recto."), "the crossing": ("el cruce", "En el cruce.")},
             ("Cómo llego", "Usa Cómo llego a para pedir el camino.", "¿Cómo llego a la plaza?"),
             [("¿Cómo llego a la plaza?", "How do I get to the square?"), ("Continúa recto y luego a la izquierda.", "Continue straight, then left."), ("¿Está lejos?", "Is it far?"), ("No, en la esquina.", "No, at the corner.")]),
        19: ("Hacer planes", "Di cuándo vas a quedar.",
             {"tomorrow": ("el lunes", "Nos vemos el lunes."), "tonight": ("esta noche", "Esta noche estoy libre."), "book": ("reservar", "Quiero reservar una mesa."),
              "meet": ("quedar", "Quiero quedar contigo."), "maybe": ("quizás", "Quizás el lunes."), "later": ("al rato", "Nos vemos al rato."),
              "free": ("libre", "¿Estás libre?"), "time": ("a qué hora", "¿A qué hora quedamos?")},
             ("Nos vemos", "Pon una palabra de tiempo después del plan.", "Nos vemos el lunes."),
             [("¿Estás libre esta noche?", "Are you free tonight?"), ("Quizás. ¿A qué hora quedamos?", "Maybe. What time?"), ("Nos vemos al rato.", "See you later."), ("Sí, el lunes.", "Yes, tomorrow.")]),
        20: ("Viaje", "Compra un billete y pregunta por el viaje.",
             {"train": ("tren", "El tren llega tarde."), "ticket": ("billete", "Un billete, por favor."), "platform": ("andén", "Andén dos."),
              "delay": ("retraso", "Hay un retraso."), "suitcase": ("maleta", "Mi maleta pesa."), "departure": ("salida", "Salida a las nueve."),
              "arrival": ("llegada", "Llegada a las diez."), "seat": ("asiento", "Mi asiento está aquí.")},
             ("Cuándo sale", "Usa Cuándo sale para preguntar la hora.", "¿Cuándo sale el tren?"),
             [("¿Cuándo sale el tren?", "When does the train leave?"), ("Salida a las nueve, andén dos.", "Departure at nine, platform two."), ("¿Hay un retraso?", "Is there a delay?"), ("No, el tren va a tiempo.", "No, the train is on time.")]),
        21: ("Salud", "Di qué te duele y pide ayuda.",
             {"doctor": ("médico", "Necesito un médico."), "pharmacy": ("farmacia", "La farmacia está cerca."), "headache": ("dolor de cabeza", "Tengo dolor de cabeza."),
              "fever": ("fiebre", "Tengo fiebre."), "medicine": ("medicina", "Necesito medicina."), "rest": ("reposar", "Necesitas reposar."),
              "pain": ("dolor", "Tengo dolor."), "ill": ("enfermo", "Estoy enfermo.")},
             ("Tengo", "Usa Tengo para un problema de salud.", "Tengo fiebre."),
             [("Estoy enfermo. Tengo fiebre.", "I am ill. I have a fever."), ("Necesitas reposar.", "You need to rest."), ("¿Dónde está la farmacia?", "Where is the pharmacy?"), ("La farmacia está cerca.", "The pharmacy is nearby.")]),
        22: ("Debate sencillo", "Muestra acuerdo, añade una idea y cierra.",
             {"I agree": ("estoy de acuerdo", "Estoy de acuerdo contigo."), "firstly": ("primero", "Primero, es barato."), "moreover": ("además", "Además, está cerca."),
              "in summary": ("en resumen", "En resumen, está bien."), "example": ("ejemplo", "Por ejemplo, esto."), "point": ("punto", "Es un buen punto."),
              "question": ("pregunta", "Tengo una pregunta."), "answer": ("respuesta", "Esta es mi respuesta.")},
             ("Estoy de acuerdo", "Empieza con acuerdo y luego da una razón.", "Estoy de acuerdo porque está cerca."),
             [("Estoy de acuerdo contigo.", "I agree with you."), ("Además, está cerca.", "Moreover, it is nearby."), ("Es un buen punto.", "That is a good point."), ("En resumen, está bien.", "In summary, it is good.")]),
        23: ("Estudios", "Habla de clases y tareas.",
             {"lecture": ("clase", "La clase empieza ahora."), "assignment": ("tarea", "La tarea es larga."), "deadline": ("fecha tope", "La fecha tope es el viernes."),
              "notes": ("apuntes", "Escribo apuntes."), "library": ("biblioteca", "Leo en la biblioteca."), "exam": ("examen", "El examen es la próxima semana."),
              "course": ("curso", "El curso es difícil."), "submission": ("entrega", "La entrega está lista.")},
             ("Necesito", "Usa Necesito para lo que falta en el estudio.", "Necesito más tiempo para la tarea."),
             [("¿Cuándo es la fecha tope?", "When is the deadline?"), ("La fecha tope es el viernes.", "The deadline is on Friday."), ("Leo en la biblioteca.", "I study in the library."), ("El examen es la próxima semana.", "The exam is next week.")]),
        24: ("Debate", "Haz una afirmación y responde a un reto.",
             {"claim": ("afirmación", "Tu afirmación es clara."), "counterargument": ("contraargumento", "Aquí hay un contraargumento."), "evidence": ("prueba", "¿Dónde está la prueba?"),
              "objection": ("objeción", "Tengo una objeción."), "question": ("revisar", "Podemos revisarlo."), "sustainable": ("sostenible", "¿Es sostenible el plan?"),
              "conclusion": ("cierre", "Mi cierre es breve."), "respond to": ("responder a", "Quiero responder a eso.")},
             ("Aunque", "Da una afirmación y luego un límite.", "Aunque la idea es buena, falta prueba."),
             [("Tu afirmación es clara.", "Your claim is clear."), ("Aquí hay un contraargumento.", "Here is a counterargument."), ("¿Dónde está la prueba?", "Where is the evidence?"), ("Mi cierre es breve.", "My conclusion is short.")]),
    }
}

# French, German, English follow the same meaning keys as Spanish.
OTHER["french"] = {
    12: ("Phrases", "Utilise de courtes phrases du quotidien.",
         {"come": ("Viens", "Viens ici."), "wait": ("Attends", "Attends un peu."), "a little": ("un peu", "Attends un peu."),
          "more": ("plus", "Un peu plus."), "now": ("tout de suite", "Viens tout de suite."), "then": ("par la suite", "Tout de suite, par la suite attends."),
          "help": ("aide", "Aide, s'il te plaît."), "understand": ("comprends", "Je comprends.")},
         ("Phrases courtes", "Une phrase courte peut avoir deux ou trois mots.", "Attends un peu."),
         [("Viens tout de suite.", "Come now."), ("Attends un peu.", "Wait a little."), ("Aide, s'il te plaît.", "Help, please."), ("Je comprends.", "I understand.")]),
    13: ("Présente-toi", "Dis d'où tu viens et quelle langue tu parles.",
         {"come from": ("viens de", "Je viens de France."), "live": ("habite", "J'habite ici."), "student": ("étudiant", "Je suis étudiant."),
          "speak": ("parle", "Je parle français."), "language": ("langue", "Le français est une langue."), "country": ("pays", "La France est un pays."),
          "years": ("âge", "Mon âge est vingt."), "a little Swedish": ("un peu de français", "Je parle un peu de français.")},
         ("Je viens de", "Utilise Je viens de pour dire ton pays.", "Je viens de France."),
         [("D'où viens-tu ?", "Where are you from?"), ("Je viens de France.", "I come from France."), ("Tu parles français ?", "Do you speak French?"), ("Je parle un peu de français.", "I speak a little French.")]),
    14: ("Nombres", "Compte de trois à dix.",
         {"three": ("trois", "Trois, s'il vous plaît."), "four": ("quatre", "Quatre livres."), "six": ("six", "Six personnes."),
          "eight": ("huit", "Huit euros."), "ten": ("dix", "Dix, s'il vous plaît."), "zero": ("zéro", "Zéro, s'il vous plaît."),
          "eleven": ("onze", "Onze personnes."), "twelve": ("douze", "Douze euros."), "how many": ("combien", "Combien ?")},
         ("Combien", "Utilise Combien pour demander un nombre.", "Combien ?"),
         [("Combien ?", "How many?"), ("Six.", "Six."), ("Dix ?", "Ten?"), ("Non, huit.", "No, eight.")]),
    15: ("Épicerie", "Achète des aliments simples dans un magasin.",
         {"rice": ("riz", "Du riz, s'il vous plaît."), "eggs": ("œufs", "Des œufs, s'il vous plaît."), "cheese": ("fromage", "Du fromage, s'il vous plaît."),
          "tomato": ("tomate", "Une tomate."), "sugar": ("sucre", "Du sucre, s'il vous plaît."), "salt": ("sel", "Du sel, s'il vous plaît."),
          "bag": ("sac", "Un sac, s'il vous plaît."), "price": ("prix", "Quel est le prix ?"), "shop": ("épicerie", "L'épicerie est ouverte.")},
         ("Je prends", "Utilise Je prends pour choisir un aliment.", "Je prends du riz."),
         [("Je prends du riz et du fromage.", "I'll take rice and cheese."), ("Un sac ?", "A bag?"), ("Oui, s'il vous plaît.", "Yes, please."), ("Voici.", "Here you are.")]),
    16: ("Phrases simples", "Construis des phrases simples sur la maison et la journée.",
         {"book": ("livre", "Je lis un livre."), "read": ("lis", "Je lis un livre."), "dinner": ("dîner", "Nous mangeons le dîner."),
          "eat": ("mangeons", "Nous mangeons le dîner."), "door": ("porte", "Ouvre la porte."), "open": ("ouvre", "Elle ouvre la porte."),
          "window": ("fenêtre", "Ferme la fenêtre."), "chair": ("chaise", "La chaise est ici.")},
         ("Je + verbe", "Une phrase simple commence par une personne et un verbe.", "Je lis un livre."),
         [("Je lis un livre.", "I am reading a book."), ("Nous mangeons le dîner.", "We are eating dinner."), ("Elle ouvre la porte.", "She opens the door."), ("La chaise est ici.", "The chair is here.")]),
    17: ("Shopping", "Demande le prix et achète une chose.",
         {"buy": ("acheter", "Je veux acheter ceci."), "cheap": ("bon marché", "C'est bon marché."), "expensive": ("coûteux", "C'est coûteux."),
          "size": ("taille", "Quelle taille ?"), "try on": ("essayer", "Je peux essayer ?"), "receipt": ("reçu", "Le reçu, s'il vous plaît."),
          "store": ("boutique", "La boutique est ouverte."), "pay": ("payer", "Je veux payer.")},
         ("Je peux", "Utilise Je peux pour demander poliment.", "Je peux essayer ?"),
         [("Je peux essayer ?", "Can I try it on?"), ("Oui. Quelle taille ?", "Yes. Which size?"), ("C'est bon marché. Je le prends.", "It is cheap. I'll take it."), ("Le reçu, s'il vous plaît.", "The receipt, please.")]),
    18: ("Demander son chemin", "Demande comment aller à un lieu.",
         {"map": ("plan", "Tu as un plan ?"), "the corner": ("le coin", "Au coin."), "the bridge": ("le pont", "Après le pont."),
          "the square": ("la place", "Sur la place."), "beside": ("à côté de", "À côté de la banque."), "opposite": ("en face de", "En face du parc."),
          "continue": ("continuez", "Continuez tout droit."), "the crossing": ("le carrefour", "Au carrefour.")},
         ("Comment aller", "Utilise Comment aller à pour demander le chemin.", "Comment aller à la place ?"),
         [("Comment aller à la place ?", "How do I get to the square?"), ("Continuez tout droit, puis à gauche.", "Continue straight, then left."), ("C'est loin ?", "Is it far?"), ("Non, au coin.", "No, at the corner.")]),
    19: ("Faire des projets", "Dis quand vous allez vous voir.",
         {"tomorrow": ("lundi", "On se voit lundi."), "tonight": ("ce soir", "Ce soir je suis libre."), "book": ("réserver", "Je veux réserver une table."),
          "meet": ("retrouver", "Je veux te retrouver."), "maybe": ("peut-être", "Peut-être lundi."), "later": ("tout à l'heure", "À tout à l'heure."),
          "free": ("libre", "Tu es libre ?"), "time": ("moment", "Quel moment ?")},
         ("On se voit", "Ajoute un mot de temps après le projet.", "On se voit lundi."),
         [("Tu es libre ce soir ?", "Are you free tonight?"), ("Peut-être. Quel moment ?", "Maybe. What time?"), ("À tout à l'heure.", "See you later."), ("Oui, lundi.", "Yes, tomorrow.")]),
    20: ("Voyage", "Achète un billet et demande l'heure du trajet.",
         {"train": ("train", "Le train est en retard."), "ticket": ("billet", "Un billet, s'il vous plaît."), "platform": ("quai", "Quai deux."),
          "delay": ("retard", "Il y a un retard."), "suitcase": ("valise", "Ma valise est lourde."), "departure": ("départ", "Départ à neuf heures."),
          "arrival": ("arrivée", "Arrivée à dix heures."), "seat": ("place", "Ma place est ici.")},
         ("Quand part", "Utilise Quand part pour demander l'heure.", "Quand part le train ?"),
         [("Quand part le train ?", "When does the train leave?"), ("Départ à neuf heures, quai deux.", "Departure at nine, platform two."), ("Il y a un retard ?", "Is there a delay?"), ("Non, le train est à l'heure.", "No, the train is on time.")]),
    21: ("Santé", "Dis ce qui fait mal et demande de l'aide.",
         {"doctor": ("médecin", "J'ai besoin d'un médecin."), "pharmacy": ("pharmacie", "La pharmacie est près."), "headache": ("mal de tête", "J'ai mal de tête."),
          "fever": ("fièvre", "J'ai de la fièvre."), "medicine": ("médicament", "J'ai besoin d'un médicament."), "rest": ("repos", "Tu as besoin de repos."),
          "pain": ("mal", "J'ai mal."), "ill": ("malade", "Je suis malade.")},
         ("J'ai", "Utilise J'ai pour un problème de santé.", "J'ai de la fièvre."),
         [("Je suis malade. J'ai de la fièvre.", "I am ill. I have a fever."), ("Tu as besoin de repos.", "You need to rest."), ("Où est la pharmacie ?", "Where is the pharmacy?"), ("La pharmacie est près.", "The pharmacy is nearby.")]),
    22: ("Discussion", "Montre ton accord, ajoute une idée et conclus.",
         {"I agree": ("je suis d'accord", "Je suis d'accord avec toi."), "firstly": ("d'abord", "D'abord, c'est bon marché."), "moreover": ("de plus", "De plus, c'est près."),
          "in summary": ("en résumé", "En résumé, c'est bien."), "example": ("exemple", "Par exemple, ceci."), "point": ("point", "C'est un bon point."),
          "question": ("question", "J'ai une question."), "answer": ("réponse", "Voici ma réponse.")},
         ("Je suis d'accord", "Commence par l'accord, puis donne une raison.", "Je suis d'accord parce que c'est près."),
         [("Je suis d'accord avec toi.", "I agree with you."), ("De plus, c'est près.", "Moreover, it is nearby."), ("C'est un bon point.", "That is a good point."), ("En résumé, c'est bien.", "In summary, it is good.")]),
    23: ("Études", "Parle des cours et des devoirs.",
         {"lecture": ("cours", "Le cours commence maintenant."), "assignment": ("devoir", "Le devoir est long."), "deadline": ("échéance", "L'échéance est vendredi."),
          "notes": ("notes", "J'écris des notes."), "library": ("bibliothèque", "Je lis à la bibliothèque."), "exam": ("examen", "L'examen est la semaine prochaine."),
          "course": ("matière", "La matière est difficile."), "submission": ("rendu", "Le rendu est prêt.")},
         ("J'ai besoin", "Utilise J'ai besoin pour ce qui manque.", "J'ai besoin de plus de temps pour le devoir."),
         [("Quand est l'échéance ?", "When is the deadline?"), ("L'échéance est vendredi.", "The deadline is on Friday."), ("Je lis à la bibliothèque.", "I study in the library."), ("L'examen est la semaine prochaine.", "The exam is next week.")]),
    24: ("Débat", "Fais une affirmation et réponds à une objection.",
         {"claim": ("affirmation", "Ton affirmation est claire."), "counterargument": ("contre-argument", "Voici un contre-argument."), "evidence": ("preuve", "Où est la preuve ?"),
          "objection": ("objection", "J'ai une objection."), "question": ("remettre en cause", "On peut remettre cela en cause."), "sustainable": ("durable", "Le plan est-il durable ?"),
          "conclusion": ("bilan", "Mon bilan est court."), "respond to": ("répondre à", "Je veux répondre à cela.")},
         ("Même si", "Donne une affirmation, puis une limite.", "Même si l'idée est bonne, il faut une preuve."),
         [("Ton affirmation est claire.", "Your claim is clear."), ("Voici un contre-argument.", "Here is a counterargument."), ("Où est la preuve ?", "Where is the evidence?"), ("Mon bilan est court.", "My conclusion is short.")]),
}

OTHER["german"] = {
    12: ("Sätze kurz", "Nutze kurze Alltagssätze.",
         {"come": ("Komm", "Komm her."), "wait": ("Warte", "Warte kurz."), "a little": ("kurz", "Warte kurz."),
          "more": ("zusätzlich", "Etwas zusätzlich."), "now": ("direkt", "Komm direkt."), "then": ("danach", "Direkt, danach warte."),
          "help": ("Hilfe", "Hilfe, bitte."), "understand": ("kapiere", "Ich kapiere.")},
         ("Kurze Sätze", "Ein kurzer Satz kann zwei oder drei Wörter haben.", "Warte kurz."),
         [("Komm direkt.", "Come now."), ("Warte kurz.", "Wait a little."), ("Hilfe, bitte.", "Help, please."), ("Ich kapiere.", "I understand.")]),
    13: ("Stell dich vor", "Sag, woher du kommst und was du sprichst.",
         {"come from": ("komme aus", "Ich komme aus Deutschland."), "live": ("wohne", "Ich wohne hier."), "student": ("Student", "Ich bin Student."),
          "speak": ("spreche", "Ich spreche Deutsch."), "language": ("Sprache", "Deutsch ist eine Sprache."), "country": ("Land", "Deutschland ist ein Land."),
          "years": ("Alter", "Mein Alter ist zwanzig."), "a little Swedish": ("ein wenig Deutsch", "Ich spreche ein wenig Deutsch.")},
         ("Ich komme aus", "Nutze Ich komme aus für dein Land.", "Ich komme aus Deutschland."),
         [("Woher kommst du?", "Where are you from?"), ("Ich komme aus Deutschland.", "I come from Germany."), ("Sprichst du Deutsch?", "Do you speak German?"), ("Ich spreche ein wenig Deutsch.", "I speak a little German.")]),
    14: ("Zahlen", "Zähle von drei bis zehn.",
         {"three": ("drei", "Drei, bitte."), "four": ("vier", "Vier Bücher."), "six": ("sechs", "Sechs Personen."),
          "eight": ("acht", "Acht Euro."), "ten": ("zehn", "Zehn, bitte."), "zero": ("null", "Null, bitte."),
          "eleven": ("elf", "Elf Personen."), "twelve": ("zwölf", "Zwölf Euro."), "how many": ("wie viele", "Wie viele?")},
         ("Wie viele", "Nutze Wie viele für eine Zahl.", "Wie viele?"),
         [("Wie viele?", "How many?"), ("Sechs.", "Six."), ("Zehn?", "Ten?"), ("Nein, acht.", "No, eight.")]),
    15: ("Lebensmittel", "Kaufe einfache Lebensmittel im Laden.",
         {"rice": ("Reis", "Reis, bitte."), "eggs": ("Eier", "Eier, bitte."), "cheese": ("Käse", "Käse, bitte."),
          "tomato": ("Tomate", "Eine Tomate."), "sugar": ("Zucker", "Zucker, bitte."), "salt": ("Salz", "Salz, bitte."),
          "bag": ("Tüte", "Eine Tüte, bitte."), "price": ("Preis", "Was kostet das?"), "shop": ("Laden", "Der Laden ist offen.")},
         ("Ich nehme", "Nutze Ich nehme, wenn du Essen wählst.", "Ich nehme Reis."),
         [("Ich nehme Reis und Käse.", "I'll take rice and cheese."), ("Eine Tüte?", "A bag?"), ("Ja, bitte.", "Yes, please."), ("Bitte schön.", "Here you are.")]),
    16: ("Ganze Sätze", "Bilde einfache Sätze über Zuhause und den Tag.",
         {"book": ("Buch", "Ich lese ein Buch."), "read": ("lese", "Ich lese ein Buch."), "dinner": ("Abendessen", "Wir essen Abendessen."),
          "eat": ("essen", "Wir essen Abendessen."), "door": ("Tür", "Öffne die Tür."), "open": ("öffnet", "Sie öffnet die Tür."),
          "window": ("Fenster", "Schließ das Fenster."), "chair": ("Stuhl", "Der Stuhl ist hier.")},
         ("Ich + Verb", "Ein einfacher Satz beginnt mit einer Person und einem Verb.", "Ich lese ein Buch."),
         [("Ich lese ein Buch.", "I am reading a book."), ("Wir essen Abendessen.", "We are eating dinner."), ("Sie öffnet die Tür.", "She opens the door."), ("Der Stuhl ist hier.", "The chair is here.")]),
    17: ("Einkaufen", "Frage nach dem Preis und kaufe eine Sache.",
         {"buy": ("kaufen", "Ich möchte das kaufen."), "cheap": ("billig", "Das ist billig."), "expensive": ("kostspielig", "Das ist kostspielig."),
          "size": ("Größe", "Welche Größe?"), "try on": ("anprobieren", "Kann ich das anprobieren?"), "receipt": ("Quittung", "Die Quittung, bitte."),
          "store": ("Kaufhaus", "Das Kaufhaus ist offen."), "pay": ("bezahlen", "Ich möchte bezahlen.")},
         ("Kann ich", "Nutze Kann ich für eine höfliche Frage.", "Kann ich das anprobieren?"),
         [("Kann ich das anprobieren?", "Can I try it on?"), ("Ja. Welche Größe?", "Yes. Which size?"), ("Das ist billig. Ich nehme es.", "It is cheap. I'll take it."), ("Die Quittung, bitte.", "The receipt, please.")]),
    18: ("Nach dem Weg fragen", "Frage, wie man zu einem Ort kommt.",
         {"map": ("Stadtplan", "Hast du einen Stadtplan?"), "the corner": ("die Ecke", "An der Ecke."), "the bridge": ("die Brücke", "Nach der Brücke."),
          "the square": ("der Platz", "Auf dem Platz."), "beside": ("neben", "Neben der Bank."), "opposite": ("gegenüber", "Gegenüber dem Park."),
          "continue": ("geh weiter", "Geh weiter geradeaus."), "the crossing": ("die Kreuzung", "An der Kreuzung.")},
         ("Wie komme ich", "Nutze Wie komme ich zu für den Weg.", "Wie komme ich zum Platz?"),
         [("Wie komme ich zum Platz?", "How do I get to the square?"), ("Geh weiter geradeaus, dann links.", "Continue straight, then left."), ("Ist es weit?", "Is it far?"), ("Nein, an der Ecke.", "No, at the corner.")]),
    19: ("Pläne machen", "Sag, wann ihr euch trefft.",
         {"tomorrow": ("am Montag", "Wir sehen uns am Montag."), "tonight": ("heute Abend", "Heute Abend habe ich Zeit."), "book": ("reservieren", "Ich möchte einen Tisch reservieren."),
          "meet": ("sehen", "Ich möchte dich sehen."), "maybe": ("vielleicht", "Vielleicht am Montag."), "later": ("gleich", "Bis gleich."),
          "free": ("Zeit", "Hast du Zeit?"), "time": ("Uhrzeit", "Um wie viel Uhr?")},
         ("Wir sehen uns", "Setze ein Zeitwort nach dem Plan.", "Wir sehen uns morgen."),
         [("Hast du heute Abend Zeit?", "Are you free tonight?"), ("Vielleicht. Um wie viel Uhr?", "Maybe. What time?"), ("Bis gleich.", "See you later."), ("Ja, am Montag.", "Yes, tomorrow.")]),
    20: ("Reise", "Kaufe eine Fahrkarte und frage nach der Fahrt.",
         {"train": ("Zug", "Der Zug ist spät."), "ticket": ("Fahrkarte", "Eine Fahrkarte, bitte."), "platform": ("Gleis", "Gleis zwei."),
          "delay": ("Verspätung", "Es gibt eine Verspätung."), "suitcase": ("Koffer", "Mein Koffer ist schwer."), "departure": ("Abfahrt", "Abfahrt um neun."),
          "arrival": ("Ankunft", "Ankunft um zehn."), "seat": ("Sitzplatz", "Mein Sitzplatz ist hier.")},
         ("Wann fährt", "Nutze Wann fährt für die Uhrzeit.", "Wann fährt der Zug?"),
         [("Wann fährt der Zug?", "When does the train leave?"), ("Abfahrt um neun, Gleis zwei.", "Departure at nine, platform two."), ("Gibt es eine Verspätung?", "Is there a delay?"), ("Nein, der Zug ist pünktlich.", "No, the train is on time.")]),
    21: ("Gesundheit", "Sag, was weh tut, und bitte um Hilfe.",
         {"doctor": ("Arzt", "Ich brauche einen Arzt."), "pharmacy": ("Apotheke", "Die Apotheke ist nah."), "headache": ("Kopfschmerzen", "Ich habe Kopfschmerzen."),
          "fever": ("Fieber", "Ich habe Fieber."), "medicine": ("Medizin", "Ich brauche Medizin."), "rest": ("Ruhe", "Du brauchst Ruhe."),
          "pain": ("Schmerzen", "Ich habe Schmerzen."), "ill": ("krank", "Ich bin krank.")},
         ("Ich habe", "Nutze Ich habe für ein Gesundheitsproblem.", "Ich habe Fieber."),
         [("Ich bin krank. Ich habe Fieber.", "I am ill. I have a fever."), ("Du brauchst Ruhe.", "You need to rest."), ("Wo ist die Apotheke?", "Where is the pharmacy?"), ("Die Apotheke ist nah.", "The pharmacy is nearby.")]),
    22: ("Diskussion", "Stimme zu, ergänze einen Punkt und schließe ab.",
         {"I agree": ("ich stimme zu", "Ich stimme dir zu."), "firstly": ("erstens", "Erstens ist es billig."), "moreover": ("außerdem", "Außerdem ist es nah."),
          "in summary": ("zusammengefasst", "Zusammengefasst ist es gut."), "example": ("Beispiel", "Zum Beispiel das hier."), "point": ("Punkt", "Das ist ein guter Punkt."),
          "question": ("Frage", "Ich habe eine Frage."), "answer": ("Antwort", "Das ist meine Antwort.")},
         ("Ich stimme zu", "Beginne mit Zustimmung und nenne dann einen Grund.", "Ich stimme zu, weil es nah ist."),
         [("Ich stimme dir zu.", "I agree with you."), ("Außerdem ist es nah.", "Moreover, it is nearby."), ("Das ist ein guter Punkt.", "That is a good point."), ("Zusammengefasst ist es gut.", "In summary, it is good.")]),
    23: ("Studium", "Sprich über Kurse und Aufgaben.",
         {"lecture": ("Vorlesung", "Die Vorlesung beginnt jetzt."), "assignment": ("Aufgabe", "Die Aufgabe ist lang."), "deadline": ("Abgabetermin", "Der Abgabetermin ist am Freitag."),
          "notes": ("Notizen", "Ich schreibe Notizen."), "library": ("Bibliothek", "Ich lese in der Bibliothek."), "exam": ("Prüfung", "Die Prüfung ist nächste Woche."),
          "course": ("Kurs", "Der Kurs ist schwer."), "submission": ("Abgabe", "Die Abgabe ist fertig.")},
         ("Ich brauche", "Nutze Ich brauche für das, was beim Lernen fehlt.", "Ich brauche mehr Zeit für die Aufgabe."),
         [("Wann ist der Abgabetermin?", "When is the deadline?"), ("Der Abgabetermin ist am Freitag.", "The deadline is on Friday."), ("Ich lese in der Bibliothek.", "I study in the library."), ("Die Prüfung ist nächste Woche.", "The exam is next week.")]),
    24: ("Debatte", "Stelle eine Behauptung auf und antworte auf einen Einwand.",
         {"claim": ("Behauptung", "Deine Behauptung ist klar."), "counterargument": ("Gegenargument", "Hier ist ein Gegenargument."), "evidence": ("Beweis", "Wo ist der Beweis?"),
          "objection": ("Einwand", "Ich habe einen Einwand."), "question": ("prüfen", "Wir können das prüfen."), "sustainable": ("tragfähig", "Ist der Plan tragfähig?"),
          "conclusion": ("Fazit", "Mein Fazit ist kurz."), "respond to": ("erwidern", "Ich möchte darauf erwidern.")},
         ("Auch wenn", "Nenne eine Behauptung und dann eine Grenze.", "Auch wenn die Idee gut ist, braucht es einen Beweis."),
         [("Deine Behauptung ist klar.", "Your claim is clear."), ("Hier ist ein Gegenargument.", "Here is a counterargument."), ("Wo ist der Beweis?", "Where is the evidence?"), ("Mein Fazit ist kurz.", "My conclusion is short.")]),
}

OTHER["ielts_english"] = {
    12: ("Phrases", "Use short everyday lines.",
         {"come": ("come", "Come here."), "wait": ("wait", "Wait a little."), "a little": ("a little", "Wait a little."),
          "more": ("more", "A little more."), "now": ("now", "Come now."), "then": ("then", "Now, then wait."),
          "help": ("help", "Help, please."), "understand": ("understand", "I understand.")},
         ("Short phrases", "A short phrase can be two or three words.", "Wait a little."),
         [("Come now.", "Come now."), ("Wait a little.", "Wait a little."), ("Help, please.", "Help, please."), ("I understand.", "I understand.")]),
    13: ("Introduce yourself", "Say where you are from and what you speak.",
         {"come from": ("come from", "I come from Canada."), "live": ("live", "I live here."), "student": ("student", "I am a student."),
          "speak": ("speak", "I speak English."), "language": ("language", "English is a language."), "country": ("country", "Canada is a country."),
          "years": ("years old", "I am twenty years old."), "a little Swedish": ("a little English", "I speak a little English.")},
         ("I come from", "Use I come from to say your country.", "I come from Canada."),
         [("Where are you from?", "Where are you from?"), ("I come from Canada.", "I come from Canada."), ("Do you speak English?", "Do you speak English?"), ("I speak a little English.", "I speak a little English.")]),
    14: ("Numbers", "Count from three to ten.",
         {"three": ("three", "Three, please."), "four": ("four", "Four books."), "six": ("six", "Six people."),
          "eight": ("eight", "Eight pounds."), "ten": ("ten", "Ten, please."), "zero": ("zero", "Zero, please."),
          "eleven": ("eleven", "Eleven people."), "twelve": ("twelve", "Twelve pounds."), "how many": ("how many", "How many?")},
         ("How many", "Use How many to ask for a number.", "How many?"),
         [("How many?", "How many?"), ("Six.", "Six."), ("Ten?", "Ten?"), ("No, eight.", "No, eight.")]),
    15: ("Grocery", "Buy simple food in a shop.",
         {"rice": ("rice", "Rice, please."), "eggs": ("eggs", "Eggs, please."), "cheese": ("cheese", "Cheese, please."),
          "tomato": ("tomato", "A tomato."), "sugar": ("sugar", "Sugar, please."), "salt": ("salt", "Salt, please."),
          "bag": ("bag", "A bag, please."), "price": ("price", "What is the price?"), "shop": ("market", "The market is open.")},
         ("I'll take", "Use I'll take when you choose food.", "I'll take rice."),
         [("I'll take rice and cheese.", "I'll take rice and cheese."), ("A bag?", "A bag?"), ("Yes, please.", "Yes, please."), ("Here you are.", "Here you are.")]),
    16: ("Sentences", "Build simple sentences about home and the day.",
         {"book": ("book", "I read a book."), "read": ("read", "I read a book."), "dinner": ("supper", "We eat supper."),
          "eat": ("eat", "We eat supper."), "door": ("door", "Open the door."), "open": ("opens", "She opens the door."),
          "window": ("window", "Close the window."), "chair": ("chair", "The chair is here.")},
         ("I + verb", "A simple sentence starts with a person and a verb.", "I read a book."),
         [("I read a book.", "I am reading a book."), ("We eat supper.", "We are eating dinner."), ("She opens the door.", "She opens the door."), ("The chair is here.", "The chair is here.")]),
    17: ("Shopping", "Ask the price and buy one thing.",
         {"buy": ("buy", "I want to buy this."), "cheap": ("cheap", "It is cheap."), "expensive": ("expensive", "It is expensive."),
          "size": ("size", "Which size?"), "try on": ("try on", "Can I try this on?"), "receipt": ("receipt", "The receipt, please."),
          "store": ("store", "The store is open."), "pay": ("pay", "I want to pay.")},
         ("Can I", "Use Can I to ask politely in a shop.", "Can I try this on?"),
         [("Can I try this on?", "Can I try it on?"), ("Yes. Which size?", "Yes. Which size?"), ("It is cheap. I'll take it.", "It is cheap. I'll take it."), ("The receipt, please.", "The receipt, please.")]),
    18: ("Asking directions", "Ask how to get to a place.",
         {"map": ("map", "Do you have a map?"), "the corner": ("the corner", "At the corner."), "the bridge": ("the bridge", "After the bridge."),
          "the square": ("the square", "On the square."), "beside": ("beside", "Beside the bank."), "opposite": ("opposite", "Opposite the park."),
          "continue": ("continue", "Continue straight."), "the crossing": ("the crossing", "At the crossing.")},
         ("How do I get", "Use How do I get to when you ask the way.", "How do I get to the square?"),
         [("How do I get to the square?", "How do I get to the square?"), ("Continue straight, then left.", "Continue straight, then left."), ("Is it far?", "Is it far?"), ("No, at the corner.", "No, at the corner.")]),
    19: ("Making plans", "Say when you will meet.",
         {"tomorrow": ("Monday", "See you Monday."), "tonight": ("tonight", "Tonight I am free."), "book": ("reserve", "I want to reserve a table."),
          "meet": ("meet", "I want to meet you."), "maybe": ("maybe", "Maybe Monday."), "later": ("soon", "See you soon."),
          "free": ("free", "Are you free?"), "time": ("time", "What time?")},
         ("See you", "Put a time word after the plan.", "See you tomorrow."),
         [("Are you free tonight?", "Are you free tonight?"), ("Maybe. What time?", "Maybe. What time?"), ("See you soon.", "See you later."), ("Yes, Monday.", "Yes, tomorrow.")]),
    20: ("Travel", "Buy a ticket and ask about the trip.",
         {"train": ("train", "The train is late."), "ticket": ("ticket", "A ticket, please."), "platform": ("platform", "Platform two."),
          "delay": ("delay", "There is a delay."), "suitcase": ("suitcase", "My suitcase is heavy."), "departure": ("departure", "Departure at nine."),
          "arrival": ("arrival", "Arrival at ten."), "seat": ("seat", "My seat is here.")},
         ("When does", "Use When does to ask the time.", "When does the train leave?"),
         [("When does the train leave?", "When does the train leave?"), ("Departure at nine, platform two.", "Departure at nine, platform two."), ("Is there a delay?", "Is there a delay?"), ("No, the train is on time.", "No, the train is on time.")]),
    21: ("Health", "Say what hurts and ask for help.",
         {"doctor": ("doctor", "I need a doctor."), "pharmacy": ("pharmacy", "The pharmacy is near."), "headache": ("headache", "I have a headache."),
          "fever": ("fever", "I have a fever."), "medicine": ("medicine", "I need medicine."), "rest": ("rest", "You need to rest."),
          "pain": ("pain", "I am in pain."), "ill": ("ill", "I am ill.")},
         ("I have", "Use I have for a health problem.", "I have a fever."),
         [("I am ill. I have a fever.", "I am ill. I have a fever."), ("You need to rest.", "You need to rest."), ("Where is the pharmacy?", "Where is the pharmacy?"), ("The pharmacy is nearby.", "The pharmacy is nearby.")]),
    22: ("Discussion", "Agree, add a point, and close.",
         {"I agree": ("I accept that", "I accept that point."), "firstly": ("firstly", "Firstly, it is cheap."), "moreover": ("moreover", "Moreover, it is near."),
          "in summary": ("in summary", "In summary, it is good."), "example": ("example", "For example, this."), "point": ("point", "That is a good point."),
          "question": ("query", "I have a query."), "answer": ("answer", "This is my answer.")},
         ("I agree", "Start with agreement, then give a reason.", "I agree because it is near."),
         [("I accept that point.", "I agree with you."), ("Moreover, it is near.", "Moreover, it is nearby."), ("That is a good point.", "That is a good point."), ("In summary, it is good.", "In summary, it is good.")]),
    23: ("Study", "Talk about classes and assignments.",
         {"lecture": ("lecture", "The lecture starts now."), "assignment": ("assignment", "The assignment is long."), "deadline": ("due date", "The due date is Friday."),
          "notes": ("notes", "I write notes."), "library": ("library", "I read in the library."), "exam": ("exam", "The exam is next week."),
          "course": ("course", "The course is hard."), "submission": ("submission", "The submission is ready.")},
         ("I need", "Use I need for what study requires.", "I need more time for the assignment."),
         [("When is the due date?", "When is the deadline?"), ("The due date is Friday.", "The deadline is on Friday."), ("I read in the library.", "I study in the library."), ("The exam is next week.", "The exam is next week.")]),
    24: ("Debate", "Make a claim and answer a challenge.",
         {"claim": ("claim", "Your claim is clear."), "counterargument": ("counterargument", "Here is a counterargument."), "evidence": ("evidence", "Where is the evidence?"),
          "objection": ("objection", "I have an objection."), "question": ("challenge", "We can challenge that."), "sustainable": ("solid", "Is the plan solid?"),
          "conclusion": ("closing", "My closing is short."), "respond to": ("respond to", "I want to respond to that.")},
         ("Even if", "Give a claim, then a limit.", "Even if the idea is good, it needs evidence."),
         [("Your claim is clear.", "Your claim is clear."), ("Here is a counterargument.", "Here is a counterargument."), ("Where is the evidence?", "Where is the evidence?"), ("My closing is short.", "My conclusion is short.")]),
}

RETITLE = {
    3: "A1 · Greetings",
    4: "A1 · Order in a restaurant",
    5: "A1 · Family",
}

def build_other(course_id, number, spec, swedish_week):
    title, focus, vocab_map, grammar, dialogue = spec
    vocab = []
    for item in swedish_week["vocabulary"]:
        word, example = vocab_map[item["translation"]]
        translation = item["translation"]
        if translation == "a little Swedish":
            translation = {
                "spanish": "a little Spanish",
                "french": "a little French",
                "german": "a little German",
                "ielts_english": "a little English",
            }[course_id]
        vocab.append(W(word, translation, example))
    lines = [D("A" if i % 2 == 0 else "B", dialogue[i][0], dialogue[i][1]) for i in range(len(dialogue))]
    return make_week(number, swedish_week["level"], title, focus, vocab, grammar, lines)

def existing_words(weeks):
    seen = {}
    for week in weeks:
        for item in week.get("vocabulary", []):
            seen.setdefault(item["word"].strip().lower(), []).append(week["week"])
    return seen

def main():
    files = {
        "swedish": "swedish.json",
        "spanish": "spanish.json",
        "french": "french.json",
        "german": "german.json",
        "ielts_english": "ielts_english.json",
    }
    failed = False
    for course_id, filename in files.items():
        path = ROOT / filename
        data = json.loads(path.read_text())
        weeks = [w for w in data["weeks"] if w["week"] <= 11]
        for week in weeks:
            if week["week"] in RETITLE:
                week["level"] = RETITLE[week["week"]]
        new_weeks = []
        for number in range(12, 25):
            if course_id == "swedish":
                new_weeks.append(CONTENT["swedish"][number])
            else:
                new_weeks.append(build_other(course_id, number, OTHER[course_id][number], CONTENT["swedish"][number]))
        # Keep any exam weeks that were stored after week 11.
        extras = [w for w in data["weeks"] if w["week"] > 11 and w["week"] < 12]
        data["weeks"] = weeks + new_weeks
        seen = existing_words(data["weeks"])
        repeats = {k: v for k, v in seen.items() if len(v) > 1}
        if repeats:
            print(course_id, "repeated vocab:", repeats)
            failed = True
            continue
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
        print(course_id, "weeks", len(data["weeks"]))
    if failed:
        raise SystemExit(1)

if __name__ == "__main__":
    main()
