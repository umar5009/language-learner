import Foundation

enum ModuleExamBank {
    static func prompts(courseId: String, level: String) -> [ModuleExamPrompt] {
        switch courseId {
        case "swedish":
            switch level {
            case "A0":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "Which letter do you hear?", speakText: "Å.", answer: "Å", wrong: ["A", "O", "Ä"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Which letter do you hear?", speakText: "Ö.", answer: "Ö", wrong: ["O", "Ä", "U"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Hej.", answer: "Hello", wrong: ["Goodbye", "Thanks", "Please"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What number do you hear?", speakText: "Tre.", answer: "Three", wrong: ["Two", "Four", "Ten"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Card: Jag heter Lea. What is the name?", speakText: "Card: Jag heter Lea. What is the name?", answer: "Lea", wrong: ["Hej", "Tack", "Sverige"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Sign: Röd. What colour is it?", speakText: "Sign: Röd. What colour is it?", answer: "Red", wrong: ["Blue", "Green", "Yellow"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: Måndag. Which day is it?", speakText: "Note: Måndag. Which day is it?", answer: "Monday", wrong: ["Sunday", "Friday", "Tuesday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Word: Sverige. What does it mean?", speakText: "Word: Sverige. What does it mean?", answer: "Sweden", wrong: ["Swedish", "Stockholm", "Norway"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: hello", speakText: "Hej", answer: "Hej", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: thank you", speakText: "Tack", answer: "Tack", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish letter after A", speakText: "B", answer: "B", wrong: [], hint: "Write the letter"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: one", speakText: "Ett", answer: "Ett", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hej", speakText: "Hej", answer: "Hej", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "Tack", speakText: "Tack", answer: "Tack", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "Å", speakText: "Å", answer: "Å", wrong: [], hint: "Say the letter"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag heter Lea", speakText: "Jag heter Lea", answer: "Jag heter Lea", wrong: [], hint: "Say your name"),
                ]
            case "A1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "God morgon.", answer: "Good morning", wrong: ["Good night", "Goodbye", "Thank you"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Jag heter Lea.", answer: "My name is Lea", wrong: ["I live here", "See you later", "I am hungry"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask for?", speakText: "En kaffe, tack.", answer: "A coffee, please", wrong: ["A ticket, please", "The bill, please", "A bag, please"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask?", speakText: "Hur många?", answer: "How many?", wrong: ["How much?", "Where is it?", "What time?"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Sign: ÖPPET. What does the sign say?", speakText: "Sign: ÖPPET. What does the sign say?", answer: "Open", wrong: ["Closed", "Exit", "Sale"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: Jag bor här. What does it mean?", speakText: "Note: Jag bor här. What does it mean?", answer: "I live here", wrong: ["I work here", "I eat here", "I wait here"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Card: Familj: mamma och pappa. Who is named?", speakText: "Card: Familj: mamma och pappa. Who is named?", answer: "Mum and dad", wrong: ["A friend", "A teacher", "A doctor"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Menu: Soppa 40 kr. What can you buy?", speakText: "Menu: Soppa 40 kr. What can you buy?", answer: "Soup", wrong: ["Bread", "Milk", "Rice"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: thank you", speakText: "Tack", answer: "Tack", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: goodbye", speakText: "Hej då", answer: "Hej då", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: I live here", speakText: "Jag bor här", answer: "Jag bor här", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Swedish for: a coffee, please", speakText: "En kaffe, tack", answer: "En kaffe, tack", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hej", speakText: "Hej", answer: "Hej", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag heter Sam", speakText: "Jag heter Sam", answer: "Jag heter Sam", wrong: [], hint: "Introduce yourself"),
        ModuleExamPrompt(skill: .speaking, prompt: "Tack", speakText: "Tack", answer: "Tack", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag bor här", speakText: "Jag bor här", answer: "Jag bor här", wrong: [], hint: "Say where you live"),
                ]
            case "A2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker do first?", speakText: "Först vaknar jag, sedan äter jag.", answer: "Wakes up, then eats", wrong: ["Goes to work first", "Sleeps all day", "Cooks dinner first"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Where is the station?", speakText: "Stationen ligger till vänster.", answer: "On the left", wrong: ["On the right", "Behind the shop", "Far away"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker want to buy?", speakText: "Jag vill köpa bröd.", answer: "Bread", wrong: ["Shoes", "A ticket", "A book"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "When will they meet?", speakText: "Vi ses på måndag.", answer: "On Monday", wrong: ["Tonight", "On Friday", "Next year"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notice: Affären öppnar klockan nio. When does the shop open?", speakText: "Notice: Affären öppnar klockan nio. When does the shop open?", answer: "At nine", wrong: ["At eight", "At noon", "At six"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Message: Jag är hemma ikväll. Where is the writer tonight?", speakText: "Message: Jag är hemma ikväll. Where is the writer tonight?", answer: "At home", wrong: ["At work", "At school", "On a train"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Sign: Gå rakt fram till torget. Where should you walk?", speakText: "Sign: Gå rakt fram till torget. Where should you walk?", answer: "Straight on to the square", wrong: ["Back to the station", "Into the shop", "Up the stairs"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: På lördag ska jag handla. What will the writer do on Saturday?", speakText: "Plan: På lördag ska jag handla. What will the writer do on Saturday?", answer: "Go shopping", wrong: ["Travel abroad", "Visit a doctor", "Start a new job"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wake up early", speakText: "Jag vaknar tidigt", answer: "Jag vaknar tidigt", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The station is on the left", speakText: "Stationen ligger till vänster", answer: "Stationen ligger till vänster", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to buy bread", speakText: "Jag vill köpa bröd", answer: "Jag vill köpa bröd", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: See you on Monday", speakText: "Vi ses på måndag", answer: "Vi ses på måndag", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag vaknar tidigt", speakText: "Jag vaknar tidigt", answer: "Jag vaknar tidigt", wrong: [], hint: "Talk about your morning"),
        ModuleExamPrompt(skill: .speaking, prompt: "Var ligger stationen?", speakText: "Var ligger stationen?", answer: "Var ligger stationen?", wrong: [], hint: "Ask where the station is"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag vill köpa bröd", speakText: "Jag vill köpa bröd", answer: "Jag vill köpa bröd", wrong: [], hint: "Ask to buy bread"),
        ModuleExamPrompt(skill: .speaking, prompt: "Vi ses på måndag", speakText: "Vi ses på måndag", answer: "Vi ses på måndag", wrong: [], hint: "Make a simple plan"),
                ]
            case "B1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What happened yesterday?", speakText: "Igår reste jag till Uppsala.", answer: "The speaker travelled to Uppsala", wrong: ["The speaker stayed home", "The speaker lost a bag", "The speaker started work"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the problem?", speakText: "Jag har ont i huvudet.", answer: "A headache", wrong: ["A late train", "A lost ticket", "A closed shop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Jag behöver en biljett till Malmö.", answer: "A ticket to Malmö", wrong: ["A hotel room", "A doctor", "A map"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What will the speaker do next week?", speakText: "Nästa vecka ska jag vila.", answer: "Rest next week", wrong: ["Travel next week", "Work every day", "Move house"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Email: Tåget är försenat med tjugo minuter. What is wrong?", speakText: "Email: Tåget är försenat med tjugo minuter. What is wrong?", answer: "The train is 20 minutes late", wrong: ["The train is cancelled", "The ticket is lost", "The station is closed"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: Jag stannar hemma för jag är sjuk. Why stay home?", speakText: "Note: Jag stannar hemma för jag är sjuk. Why stay home?", answer: "The writer is ill", wrong: ["The writer is busy", "The writer is travelling", "The writer is shopping"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: Först bokar jag biljetten, sedan packar jag. What comes first?", speakText: "Plan: Först bokar jag biljetten, sedan packar jag. What comes first?", answer: "Book the ticket", wrong: ["Pack the bag", "Call a doctor", "Buy food"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Diary: Igår vilade jag hela dagen. What did the writer do yesterday?", speakText: "Diary: Igår vilade jag hela dagen. What did the writer do yesterday?", answer: "Rested all day", wrong: ["Worked all day", "Travelled all day", "Studied all night"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Yesterday I travelled to Uppsala", speakText: "Igår reste jag till Uppsala", answer: "Igår reste jag till Uppsala", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have a headache", speakText: "Jag har ont i huvudet", answer: "Jag har ont i huvudet", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need a ticket to Malmö", speakText: "Jag behöver en biljett till Malmö", answer: "Jag behöver en biljett till Malmö", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Next week I will rest", speakText: "Nästa vecka ska jag vila", answer: "Nästa vecka ska jag vila", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Igår reste jag till Uppsala", speakText: "Igår reste jag till Uppsala", answer: "Igår reste jag till Uppsala", wrong: [], hint: "Talk about yesterday"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag har ont i huvudet", speakText: "Jag har ont i huvudet", answer: "Jag har ont i huvudet", wrong: [], hint: "Say how you feel"),
        ModuleExamPrompt(skill: .speaking, prompt: "När går tåget?", speakText: "När går tåget?", answer: "När går tåget?", wrong: [], hint: "Ask about a train time"),
        ModuleExamPrompt(skill: .speaking, prompt: "Nästa vecka ska jag vila", speakText: "Nästa vecka ska jag vila", answer: "Nästa vecka ska jag vila", wrong: [], hint: "Talk about a plan"),
                ]
            case "B2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What is the speaker's view?", speakText: "Jag tycker att planen är bra eftersom den är tydlig.", answer: "The plan is good because it is clear", wrong: ["The plan is too expensive", "The plan is unclear", "The plan should stop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker add?", speakText: "Dessutom sparar vi tid.", answer: "They also save time", wrong: ["They lose money", "They need more people", "They cancel the meeting"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker conclude?", speakText: "Sammanfattningsvis är jag positiv.", answer: "The speaker is positive overall", wrong: ["The speaker is unsure", "The speaker disagrees", "The speaker changes the topic"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker question?", speakText: "Jag undrar om det räcker.", answer: "Whether it is enough", wrong: ["Whether it is free", "Whether it is late", "Whether it is closed"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Comment: Å ena sidan är kursen dyr, men den ger bra stöd. What is the balanced view?", speakText: "Comment: Å ena sidan är kursen dyr, men den ger bra stöd. What is the balanced view?", answer: "The course is expensive but supportive", wrong: ["The course is cheap and weak", "The course is free", "The course has no support"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Post: Jag håller med, eftersom exemplet är konkret. Why agree?", speakText: "Post: Jag håller med, eftersom exemplet är konkret. Why agree?", answer: "The example is concrete", wrong: ["The example is missing", "The price is low", "The writer is tired"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: Vi behöver mer tid, annars blir resultatet svagt. What happens without more time?", speakText: "Note: Vi behöver mer tid, annars blir resultatet svagt. What happens without more time?", answer: "The result will be weak", wrong: ["The result will be free", "The meeting will be short", "The plan will be cheap"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Reply: Jag ser poängen, men jag drar en annan slutsats. What does the writer do?", speakText: "Reply: Jag ser poängen, men jag drar en annan slutsats. What does the writer do?", answer: "Sees the point but concludes differently", wrong: ["Fully agrees", "Ignores the topic", "Asks for a refund"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I think the plan is good because it is clear", speakText: "Jag tycker att planen är bra eftersom den är tydlig", answer: "Jag tycker att planen är bra eftersom den är tydlig", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In addition, we save time", speakText: "Dessutom sparar vi tid", answer: "Dessutom sparar vi tid", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In summary, I am positive", speakText: "Sammanfattningsvis är jag positiv", answer: "Sammanfattningsvis är jag positiv", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wonder if it is enough", speakText: "Jag undrar om det räcker", answer: "Jag undrar om det räcker", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag tycker att planen är bra eftersom den är tydlig", speakText: "Jag tycker att planen är bra eftersom den är tydlig", answer: "Jag tycker att planen är bra eftersom den är tydlig", wrong: [], hint: "Give an opinion with a reason"),
        ModuleExamPrompt(skill: .speaking, prompt: "Dessutom sparar vi tid", speakText: "Dessutom sparar vi tid", answer: "Dessutom sparar vi tid", wrong: [], hint: "Add a supporting point"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag håller med", speakText: "Jag håller med", answer: "Jag håller med", wrong: [], hint: "Agree in a discussion"),
        ModuleExamPrompt(skill: .speaking, prompt: "Sammanfattningsvis är jag positiv", speakText: "Sammanfattningsvis är jag positiv", answer: "Sammanfattningsvis är jag positiv", wrong: [], hint: "Close with a conclusion"),
                ]
            case "C1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What experience does the speaker have?", speakText: "Jag har arbetat med kunder i tre år.", answer: "Three years with customers", wrong: ["Three months of study", "No work experience", "A short holiday job only"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the assignment about?", speakText: "Uppgiften handlar om att jämföra två källor.", answer: "Comparing two sources", wrong: ["Booking a trip", "Cooking dinner", "Buying clothes"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What deadline is given?", speakText: "Sista dag är på fredag.", answer: "Friday", wrong: ["Monday", "Tonight", "Next month"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Jag behöver tydligare instruktioner.", answer: "Clearer instructions", wrong: ["A longer holiday", "A cheaper ticket", "A new phone"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Ad: Vi söker en person med erfarenhet av planering. What is required?", speakText: "Ad: Vi söker en person med erfarenhet av planering. What is required?", answer: "Planning experience", wrong: ["A driving licence only", "No experience", "A medical degree"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Email: Lämna in anteckningarna före föreläsningen. What should be handed in?", speakText: "Email: Lämna in anteckningarna före föreläsningen. What should be handed in?", answer: "The notes", wrong: ["The ticket", "The receipt", "The keys"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Guide: Börja med målet, sedan ge ett exempel. How should the text start?", speakText: "Guide: Börja med målet, sedan ge ett exempel. How should the text start?", answer: "With the goal", wrong: ["With a joke", "With a price", "With a greeting only"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Review: Arbetet är noggrant, men slutsatsen är kort. What is the weakness?", speakText: "Review: Arbetet är noggrant, men slutsatsen är kort. What is the weakness?", answer: "The conclusion is short", wrong: ["The work is careless", "The topic is missing", "The notes are lost"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have worked with customers for three years", speakText: "Jag har arbetat med kunder i tre år", answer: "Jag har arbetat med kunder i tre år", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The assignment is about comparing two sources", speakText: "Uppgiften handlar om att jämföra två källor", answer: "Uppgiften handlar om att jämföra två källor", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The deadline is Friday", speakText: "Sista dag är på fredag", answer: "Sista dag är på fredag", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need clearer instructions", speakText: "Jag behöver tydligare instruktioner", answer: "Jag behöver tydligare instruktioner", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag har arbetat med kunder i tre år", speakText: "Jag har arbetat med kunder i tre år", answer: "Jag har arbetat med kunder i tre år", wrong: [], hint: "Talk about work experience"),
        ModuleExamPrompt(skill: .speaking, prompt: "Uppgiften handlar om att jämföra två källor", speakText: "Uppgiften handlar om att jämföra två källor", answer: "Uppgiften handlar om att jämföra två källor", wrong: [], hint: "Explain an assignment"),
        ModuleExamPrompt(skill: .speaking, prompt: "Sista dag är på fredag", speakText: "Sista dag är på fredag", answer: "Sista dag är på fredag", wrong: [], hint: "State a deadline"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag behöver tydligare instruktioner", speakText: "Jag behöver tydligare instruktioner", answer: "Jag behöver tydligare instruktioner", wrong: [], hint: "Ask for clearer instructions"),
                ]
            case "C2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker balance the idea?", speakText: "Å ena sidan är det dyrt, å andra sidan är det användbart.", answer: "It is expensive but useful", wrong: ["It is cheap and useless", "It is free", "It is only expensive"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say the result depends on?", speakText: "Det beror på situationen.", answer: "The situation", wrong: ["The weather only", "The price only", "The colour"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker claim is true?", speakText: "I själva verket är det enkelt.", answer: "In fact it is simple", wrong: ["In fact it is impossible", "In fact it is illegal", "In fact it is late"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker reply?", speakText: "Jag vill bemöta det med ett exempel.", answer: "By answering with an example", wrong: ["By changing the subject", "By ending the talk", "By asking for a price"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Essay: Påståendet håller bara om man bortser från kostnaden. When does the claim hold?", speakText: "Essay: Påståendet håller bara om man bortser från kostnaden. When does the claim hold?", answer: "Only if cost is ignored", wrong: ["Always", "Never", "Only on Friday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Review: Texten är precis, men beviset är tunt. What is thin?", speakText: "Review: Texten är precis, men beviset är tunt. What is thin?", answer: "The evidence", wrong: ["The title", "The greeting", "The date"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Debate note: Motparten har en poäng, men slutsatsen följer inte. What does not follow?", speakText: "Debate note: Motparten har en poäng, men slutsatsen följer inte. What does not follow?", answer: "The conclusion", wrong: ["The greeting", "The price", "The timetable"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Closing: Min avslutning är kort och tydlig. How is the close described?", speakText: "Closing: Min avslutning är kort och tydlig. How is the close described?", answer: "Short and clear", wrong: ["Long and vague", "Angry", "Missing"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: On the one hand it is expensive, on the other hand it is useful", speakText: "Å ena sidan är det dyrt, å andra sidan är det användbart", answer: "Å ena sidan är det dyrt, å andra sidan är det användbart", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: It depends on the situation", speakText: "Det beror på situationen", answer: "Det beror på situationen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In fact it is simple", speakText: "I själva verket är det enkelt", answer: "I själva verket är det enkelt", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to answer that with an example", speakText: "Jag vill bemöta det med ett exempel", answer: "Jag vill bemöta det med ett exempel", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Å ena sidan är det dyrt, å andra sidan är det användbart", speakText: "Å ena sidan är det dyrt, å andra sidan är det användbart", answer: "Å ena sidan är det dyrt, å andra sidan är det användbart", wrong: [], hint: "Balance two sides"),
        ModuleExamPrompt(skill: .speaking, prompt: "Det beror på situationen", speakText: "Det beror på situationen", answer: "Det beror på situationen", wrong: [], hint: "Qualify a claim"),
        ModuleExamPrompt(skill: .speaking, prompt: "I själva verket är det enkelt", speakText: "I själva verket är det enkelt", answer: "I själva verket är det enkelt", wrong: [], hint: "Correct a mistaken view"),
        ModuleExamPrompt(skill: .speaking, prompt: "Jag vill bemöta det med ett exempel", speakText: "Jag vill bemöta det med ett exempel", answer: "Jag vill bemöta det med ett exempel", wrong: [], hint: "Reply with evidence"),
                ]
            default:
                return []
            }
        case "spanish":
            switch level {
            case "A1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Buenos días.", answer: "Good morning", wrong: ["Good night", "Goodbye", "Thank you"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Me llamo Lea.", answer: "My name is Lea", wrong: ["I live here", "See you later", "I am hungry"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask for?", speakText: "Un café, por favor.", answer: "A coffee, please", wrong: ["A ticket, please", "The bill, please", "A bag, please"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask?", speakText: "¿Cuántos?", answer: "How many?", wrong: ["How much?", "Where is it?", "What time?"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Letrero: ABIERTO. What does the sign say?", speakText: "Letrero: ABIERTO. What does the sign say?", answer: "Open", wrong: ["Closed", "Exit", "Sale"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nota: Vivo aquí. What does it mean?", speakText: "Nota: Vivo aquí. What does it mean?", answer: "I live here", wrong: ["I work here", "I eat here", "I wait here"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Tarjeta: Familia: mamá y papá. Who is named?", speakText: "Tarjeta: Familia: mamá y papá. Who is named?", answer: "Mum and dad", wrong: ["A friend", "A teacher", "A doctor"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Menú: Sopa 4 €. What can you buy?", speakText: "Menú: Sopa 4 €. What can you buy?", answer: "Soup", wrong: ["Bread", "Milk", "Rice"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Spanish for: thank you", speakText: "Gracias", answer: "Gracias", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Spanish for: goodbye", speakText: "Adiós", answer: "Adiós", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Spanish for: I live here", speakText: "Vivo aquí", answer: "Vivo aquí", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the Spanish for: a coffee, please", speakText: "Un café, por favor", answer: "Un café, por favor", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hola", speakText: "Hola", answer: "Hola", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "Me llamo Sam", speakText: "Me llamo Sam", answer: "Me llamo Sam", wrong: [], hint: "Introduce yourself"),
        ModuleExamPrompt(skill: .speaking, prompt: "Gracias", speakText: "Gracias", answer: "Gracias", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "Vivo aquí", speakText: "Vivo aquí", answer: "Vivo aquí", wrong: [], hint: "Say where you live"),
                ]
            case "A2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker do first?", speakText: "Primero me despierto, luego como.", answer: "Wakes up, then eats", wrong: ["Goes to work first", "Sleeps all day", "Cooks dinner first"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Where is the station?", speakText: "La estación está a la izquierda.", answer: "On the left", wrong: ["On the right", "Behind the shop", "Far away"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker want to buy?", speakText: "Quiero comprar pan.", answer: "Bread", wrong: ["Shoes", "A ticket", "A book"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "When will they meet?", speakText: "Nos vemos el lunes.", answer: "On Monday", wrong: ["Tonight", "On Friday", "Next year"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Aviso: La tienda abre a las nueve. When does the shop open?", speakText: "Aviso: La tienda abre a las nueve. When does the shop open?", answer: "At nine", wrong: ["At eight", "At noon", "At six"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Mensaje: Esta noche estoy en casa. Where is the writer tonight?", speakText: "Mensaje: Esta noche estoy en casa. Where is the writer tonight?", answer: "At home", wrong: ["At work", "At school", "On a train"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Letrero: Siga recto hasta la plaza. Where should you walk?", speakText: "Letrero: Siga recto hasta la plaza. Where should you walk?", answer: "Straight on to the square", wrong: ["Back to the station", "Into the shop", "Up the stairs"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: El sábado voy a comprar. What will the writer do on Saturday?", speakText: "Plan: El sábado voy a comprar. What will the writer do on Saturday?", answer: "Go shopping", wrong: ["Travel abroad", "Visit a doctor", "Start a new job"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wake up early", speakText: "Me despierto temprano", answer: "Me despierto temprano", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The station is on the left", speakText: "La estación está a la izquierda", answer: "La estación está a la izquierda", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to buy bread", speakText: "Quiero comprar pan", answer: "Quiero comprar pan", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: See you on Monday", speakText: "Nos vemos el lunes", answer: "Nos vemos el lunes", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Me despierto temprano", speakText: "Me despierto temprano", answer: "Me despierto temprano", wrong: [], hint: "Talk about your morning"),
        ModuleExamPrompt(skill: .speaking, prompt: "¿Dónde está la estación?", speakText: "¿Dónde está la estación?", answer: "¿Dónde está la estación?", wrong: [], hint: "Ask where the station is"),
        ModuleExamPrompt(skill: .speaking, prompt: "Quiero comprar pan", speakText: "Quiero comprar pan", answer: "Quiero comprar pan", wrong: [], hint: "Ask to buy bread"),
        ModuleExamPrompt(skill: .speaking, prompt: "Nos vemos el lunes", speakText: "Nos vemos el lunes", answer: "Nos vemos el lunes", wrong: [], hint: "Make a simple plan"),
                ]
            case "B1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What happened yesterday?", speakText: "Ayer viajé a Toledo.", answer: "The speaker travelled to Toledo", wrong: ["The speaker stayed home", "The speaker lost a bag", "The speaker started work"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the problem?", speakText: "Me duele la cabeza.", answer: "A headache", wrong: ["A late train", "A lost ticket", "A closed shop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Necesito un billete a Sevilla.", answer: "A ticket to Seville", wrong: ["A hotel room", "A doctor", "A map"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What will the speaker do next week?", speakText: "La próxima semana voy a descansar.", answer: "Rest next week", wrong: ["Travel next week", "Work every day", "Move house"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Correo: El tren llega veinte minutos tarde. What is wrong?", speakText: "Correo: El tren llega veinte minutos tarde. What is wrong?", answer: "The train is 20 minutes late", wrong: ["The train is cancelled", "The ticket is lost", "The station is closed"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nota: Me quedo en casa porque estoy enfermo. Why stay home?", speakText: "Nota: Me quedo en casa porque estoy enfermo. Why stay home?", answer: "The writer is ill", wrong: ["The writer is busy", "The writer is travelling", "The writer is shopping"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: Primero reservo el billete, luego hago la maleta. What comes first?", speakText: "Plan: Primero reservo el billete, luego hago la maleta. What comes first?", answer: "Book the ticket", wrong: ["Pack the bag", "Call a doctor", "Buy food"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Diario: Ayer descansé todo el día. What did the writer do yesterday?", speakText: "Diario: Ayer descansé todo el día. What did the writer do yesterday?", answer: "Rested all day", wrong: ["Worked all day", "Travelled all day", "Studied all night"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Yesterday I travelled to Toledo", speakText: "Ayer viajé a Toledo", answer: "Ayer viajé a Toledo", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have a headache", speakText: "Me duele la cabeza", answer: "Me duele la cabeza", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need a ticket to Seville", speakText: "Necesito un billete a Sevilla", answer: "Necesito un billete a Sevilla", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Next week I will rest", speakText: "La próxima semana voy a descansar", answer: "La próxima semana voy a descansar", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ayer viajé a Toledo", speakText: "Ayer viajé a Toledo", answer: "Ayer viajé a Toledo", wrong: [], hint: "Talk about yesterday"),
        ModuleExamPrompt(skill: .speaking, prompt: "Me duele la cabeza", speakText: "Me duele la cabeza", answer: "Me duele la cabeza", wrong: [], hint: "Say how you feel"),
        ModuleExamPrompt(skill: .speaking, prompt: "¿A qué hora sale el tren?", speakText: "¿A qué hora sale el tren?", answer: "¿A qué hora sale el tren?", wrong: [], hint: "Ask about a train time"),
        ModuleExamPrompt(skill: .speaking, prompt: "La próxima semana voy a descansar", speakText: "La próxima semana voy a descansar", answer: "La próxima semana voy a descansar", wrong: [], hint: "Talk about a plan"),
                ]
            case "B2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What is the speaker's view?", speakText: "Creo que el plan es bueno porque es claro.", answer: "The plan is good because it is clear", wrong: ["The plan is too expensive", "The plan is unclear", "The plan should stop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker add?", speakText: "Además ahorramos tiempo.", answer: "They also save time", wrong: ["They lose money", "They need more people", "They cancel the meeting"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker conclude?", speakText: "En resumen, soy positivo.", answer: "The speaker is positive overall", wrong: ["The speaker is unsure", "The speaker disagrees", "The speaker changes the topic"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker question?", speakText: "Me pregunto si es suficiente.", answer: "Whether it is enough", wrong: ["Whether it is free", "Whether it is late", "Whether it is closed"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Comentario: Por un lado el curso es caro, pero da buen apoyo. What is the balanced view?", speakText: "Comentario: Por un lado el curso es caro, pero da buen apoyo. What is the balanced view?", answer: "The course is expensive but supportive", wrong: ["The course is cheap and weak", "The course is free", "The course has no support"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Mensaje: Estoy de acuerdo porque el ejemplo es concreto. Why agree?", speakText: "Mensaje: Estoy de acuerdo porque el ejemplo es concreto. Why agree?", answer: "The example is concrete", wrong: ["The example is missing", "The price is low", "The writer is tired"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nota: Necesitamos más tiempo; si no, el resultado será débil. What happens without more time?", speakText: "Nota: Necesitamos más tiempo; si no, el resultado será débil. What happens without more time?", answer: "The result will be weak", wrong: ["The result will be free", "The meeting will be short", "The plan will be cheap"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Respuesta: Veo el punto, pero llego a otra conclusión. What does the writer do?", speakText: "Respuesta: Veo el punto, pero llego a otra conclusión. What does the writer do?", answer: "Sees the point but concludes differently", wrong: ["Fully agrees", "Ignores the topic", "Asks for a refund"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I think the plan is good because it is clear", speakText: "Creo que el plan es bueno porque es claro", answer: "Creo que el plan es bueno porque es claro", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In addition, we save time", speakText: "Además ahorramos tiempo", answer: "Además ahorramos tiempo", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In summary, I am positive", speakText: "En resumen, soy positivo", answer: "En resumen, soy positivo", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wonder if it is enough", speakText: "Me pregunto si es suficiente", answer: "Me pregunto si es suficiente", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Creo que el plan es bueno porque es claro", speakText: "Creo que el plan es bueno porque es claro", answer: "Creo que el plan es bueno porque es claro", wrong: [], hint: "Give an opinion with a reason"),
        ModuleExamPrompt(skill: .speaking, prompt: "Además ahorramos tiempo", speakText: "Además ahorramos tiempo", answer: "Además ahorramos tiempo", wrong: [], hint: "Add a supporting point"),
        ModuleExamPrompt(skill: .speaking, prompt: "Estoy de acuerdo", speakText: "Estoy de acuerdo", answer: "Estoy de acuerdo", wrong: [], hint: "Agree in a discussion"),
        ModuleExamPrompt(skill: .speaking, prompt: "En resumen, soy positivo", speakText: "En resumen, soy positivo", answer: "En resumen, soy positivo", wrong: [], hint: "Close with a conclusion"),
                ]
            case "C1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What experience does the speaker have?", speakText: "He trabajado con clientes durante tres años.", answer: "Three years with customers", wrong: ["Three months of study", "No work experience", "A short holiday job only"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the assignment about?", speakText: "La tarea consiste en comparar dos fuentes.", answer: "Comparing two sources", wrong: ["Booking a trip", "Cooking dinner", "Buying clothes"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What deadline is given?", speakText: "La fecha tope es el viernes.", answer: "Friday", wrong: ["Monday", "Tonight", "Next month"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Necesito instrucciones más claras.", answer: "Clearer instructions", wrong: ["A longer holiday", "A cheaper ticket", "A new phone"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Anuncio: Buscamos a alguien con experiencia en planificación. What is required?", speakText: "Anuncio: Buscamos a alguien con experiencia en planificación. What is required?", answer: "Planning experience", wrong: ["A driving licence only", "No experience", "A medical degree"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Correo: Entreguen las notas antes de la clase. What should be handed in?", speakText: "Correo: Entreguen las notas antes de la clase. What should be handed in?", answer: "The notes", wrong: ["The ticket", "The receipt", "The keys"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Guía: Empiece con el objetivo y luego dé un ejemplo. How should the text start?", speakText: "Guía: Empiece con el objetivo y luego dé un ejemplo. How should the text start?", answer: "With the goal", wrong: ["With a joke", "With a price", "With a greeting only"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Reseña: El trabajo es cuidadoso, pero el cierre es breve. What is the weakness?", speakText: "Reseña: El trabajo es cuidadoso, pero el cierre es breve. What is the weakness?", answer: "The close is short", wrong: ["The work is careless", "The topic is missing", "The notes are lost"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have worked with customers for three years", speakText: "He trabajado con clientes durante tres años", answer: "He trabajado con clientes durante tres años", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The assignment is about comparing two sources", speakText: "La tarea consiste en comparar dos fuentes", answer: "La tarea consiste en comparar dos fuentes", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The deadline is Friday", speakText: "La fecha tope es el viernes", answer: "La fecha tope es el viernes", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need clearer instructions", speakText: "Necesito instrucciones más claras", answer: "Necesito instrucciones más claras", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "He trabajado con clientes durante tres años", speakText: "He trabajado con clientes durante tres años", answer: "He trabajado con clientes durante tres años", wrong: [], hint: "Talk about work experience"),
        ModuleExamPrompt(skill: .speaking, prompt: "La tarea consiste en comparar dos fuentes", speakText: "La tarea consiste en comparar dos fuentes", answer: "La tarea consiste en comparar dos fuentes", wrong: [], hint: "Explain an assignment"),
        ModuleExamPrompt(skill: .speaking, prompt: "La fecha tope es el viernes", speakText: "La fecha tope es el viernes", answer: "La fecha tope es el viernes", wrong: [], hint: "State a deadline"),
        ModuleExamPrompt(skill: .speaking, prompt: "Necesito instrucciones más claras", speakText: "Necesito instrucciones más claras", answer: "Necesito instrucciones más claras", wrong: [], hint: "Ask for clearer instructions"),
                ]
            case "C2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker balance the idea?", speakText: "Por un lado es caro; por otro, es útil.", answer: "It is expensive but useful", wrong: ["It is cheap and useless", "It is free", "It is only expensive"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say the result depends on?", speakText: "Depende de la situación.", answer: "The situation", wrong: ["The weather only", "The price only", "The colour"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker claim is true?", speakText: "En realidad es sencillo.", answer: "In fact it is simple", wrong: ["In fact it is impossible", "In fact it is illegal", "In fact it is late"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker reply?", speakText: "Quiero responder a eso con un ejemplo.", answer: "By answering with an example", wrong: ["By changing the subject", "By ending the talk", "By asking for a price"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Ensayo: La afirmación solo vale si se ignora el coste. When does the claim hold?", speakText: "Ensayo: La afirmación solo vale si se ignora el coste. When does the claim hold?", answer: "Only if cost is ignored", wrong: ["Always", "Never", "Only on Friday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Reseña: El texto es preciso, pero la prueba es débil. What is weak?", speakText: "Reseña: El texto es preciso, pero la prueba es débil. What is weak?", answer: "The evidence", wrong: ["The title", "The greeting", "The date"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nota: La otra parte tiene razón en un punto, pero la conclusión no se sigue. What does not follow?", speakText: "Nota: La otra parte tiene razón en un punto, pero la conclusión no se sigue. What does not follow?", answer: "The conclusion", wrong: ["The greeting", "The price", "The timetable"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Cierre: Mi cierre es breve y claro. How is the close described?", speakText: "Cierre: Mi cierre es breve y claro. How is the close described?", answer: "Short and clear", wrong: ["Long and vague", "Angry", "Missing"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: On the one hand it is expensive, on the other hand it is useful", speakText: "Por un lado es caro; por otro, es útil", answer: "Por un lado es caro; por otro, es útil", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: It depends on the situation", speakText: "Depende de la situación", answer: "Depende de la situación", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In fact it is simple", speakText: "En realidad es sencillo", answer: "En realidad es sencillo", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to answer that with an example", speakText: "Quiero responder a eso con un ejemplo", answer: "Quiero responder a eso con un ejemplo", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Por un lado es caro; por otro, es útil", speakText: "Por un lado es caro; por otro, es útil", answer: "Por un lado es caro; por otro, es útil", wrong: [], hint: "Balance two sides"),
        ModuleExamPrompt(skill: .speaking, prompt: "Depende de la situación", speakText: "Depende de la situación", answer: "Depende de la situación", wrong: [], hint: "Qualify a claim"),
        ModuleExamPrompt(skill: .speaking, prompt: "En realidad es sencillo", speakText: "En realidad es sencillo", answer: "En realidad es sencillo", wrong: [], hint: "Correct a mistaken view"),
        ModuleExamPrompt(skill: .speaking, prompt: "Quiero responder a eso con un ejemplo", speakText: "Quiero responder a eso con un ejemplo", answer: "Quiero responder a eso con un ejemplo", wrong: [], hint: "Reply with evidence"),
                ]
            default:
                return []
            }
        case "french":
            switch level {
            case "A1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Bonjour.", answer: "Hello", wrong: ["Good night", "Goodbye", "Thank you"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Je m'appelle Lea.", answer: "My name is Lea", wrong: ["I live here", "See you later", "I am hungry"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask for?", speakText: "Un café, s'il vous plaît.", answer: "A coffee, please", wrong: ["A ticket, please", "The bill, please", "A bag, please"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask?", speakText: "Combien ?", answer: "How many?", wrong: ["How much?", "Where is it?", "What time?"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Panneau : OUVERT. What does the sign say?", speakText: "Panneau : OUVERT. What does the sign say?", answer: "Open", wrong: ["Closed", "Exit", "Sale"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note : J'habite ici. What does it mean?", speakText: "Note : J'habite ici. What does it mean?", answer: "I live here", wrong: ["I work here", "I eat here", "I wait here"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Carte : Famille : maman et papa. Who is named?", speakText: "Carte : Famille : maman et papa. Who is named?", answer: "Mum and dad", wrong: ["A friend", "A teacher", "A doctor"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Menu : Soupe 4 €. What can you buy?", speakText: "Menu : Soupe 4 €. What can you buy?", answer: "Soup", wrong: ["Bread", "Milk", "Rice"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the French for: thank you", speakText: "Merci", answer: "Merci", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the French for: goodbye", speakText: "Au revoir", answer: "Au revoir", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the French for: I live here", speakText: "J'habite ici", answer: "J'habite ici", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the French for: a coffee, please", speakText: "Un café, s'il vous plaît", answer: "Un café, s'il vous plaît", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Bonjour", speakText: "Bonjour", answer: "Bonjour", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je m'appelle Sam", speakText: "Je m'appelle Sam", answer: "Je m'appelle Sam", wrong: [], hint: "Introduce yourself"),
        ModuleExamPrompt(skill: .speaking, prompt: "Merci", speakText: "Merci", answer: "Merci", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "J'habite ici", speakText: "J'habite ici", answer: "J'habite ici", wrong: [], hint: "Say where you live"),
                ]
            case "A2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker do first?", speakText: "D'abord je me réveille, ensuite je mange.", answer: "Wakes up, then eats", wrong: ["Goes to work first", "Sleeps all day", "Cooks dinner first"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Where is the station?", speakText: "La gare est à gauche.", answer: "On the left", wrong: ["On the right", "Behind the shop", "Far away"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker want to buy?", speakText: "Je veux acheter du pain.", answer: "Bread", wrong: ["Shoes", "A ticket", "A book"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "When will they meet?", speakText: "On se voit lundi.", answer: "On Monday", wrong: ["Tonight", "On Friday", "Next year"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Avis : Le magasin ouvre à neuf heures. When does the shop open?", speakText: "Avis : Le magasin ouvre à neuf heures. When does the shop open?", answer: "At nine", wrong: ["At eight", "At noon", "At six"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Message : Ce soir je suis à la maison. Where is the writer tonight?", speakText: "Message : Ce soir je suis à la maison. Where is the writer tonight?", answer: "At home", wrong: ["At work", "At school", "On a train"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Panneau : Allez tout droit jusqu'à la place. Where should you walk?", speakText: "Panneau : Allez tout droit jusqu'à la place. Where should you walk?", answer: "Straight on to the square", wrong: ["Back to the station", "Into the shop", "Up the stairs"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Projet : Samedi je vais faire les courses. What will the writer do on Saturday?", speakText: "Projet : Samedi je vais faire les courses. What will the writer do on Saturday?", answer: "Go shopping", wrong: ["Travel abroad", "Visit a doctor", "Start a new job"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wake up early", speakText: "Je me réveille tôt", answer: "Je me réveille tôt", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The station is on the left", speakText: "La gare est à gauche", answer: "La gare est à gauche", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to buy bread", speakText: "Je veux acheter du pain", answer: "Je veux acheter du pain", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: See you on Monday", speakText: "On se voit lundi", answer: "On se voit lundi", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je me réveille tôt", speakText: "Je me réveille tôt", answer: "Je me réveille tôt", wrong: [], hint: "Talk about your morning"),
        ModuleExamPrompt(skill: .speaking, prompt: "Où est la gare ?", speakText: "Où est la gare ?", answer: "Où est la gare ?", wrong: [], hint: "Ask where the station is"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je veux acheter du pain", speakText: "Je veux acheter du pain", answer: "Je veux acheter du pain", wrong: [], hint: "Ask to buy bread"),
        ModuleExamPrompt(skill: .speaking, prompt: "On se voit lundi", speakText: "On se voit lundi", answer: "On se voit lundi", wrong: [], hint: "Make a simple plan"),
                ]
            case "B1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What happened yesterday?", speakText: "Hier je suis allé à Lyon.", answer: "The speaker went to Lyon", wrong: ["The speaker stayed home", "The speaker lost a bag", "The speaker started work"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the problem?", speakText: "J'ai mal à la tête.", answer: "A headache", wrong: ["A late train", "A lost ticket", "A closed shop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "J'ai besoin d'un billet pour Lille.", answer: "A ticket to Lille", wrong: ["A hotel room", "A doctor", "A map"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What will the speaker do next week?", speakText: "La semaine prochaine je vais me reposer.", answer: "Rest next week", wrong: ["Travel next week", "Work every day", "Move house"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Courriel : Le train a vingt minutes de retard. What is wrong?", speakText: "Courriel : Le train a vingt minutes de retard. What is wrong?", answer: "The train is 20 minutes late", wrong: ["The train is cancelled", "The ticket is lost", "The station is closed"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note : Je reste à la maison parce que je suis malade. Why stay home?", speakText: "Note : Je reste à la maison parce que je suis malade. Why stay home?", answer: "The writer is ill", wrong: ["The writer is busy", "The writer is travelling", "The writer is shopping"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Projet : D'abord je réserve le billet, ensuite je fais ma valise. What comes first?", speakText: "Projet : D'abord je réserve le billet, ensuite je fais ma valise. What comes first?", answer: "Book the ticket", wrong: ["Pack the bag", "Call a doctor", "Buy food"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Journal : Hier je me suis reposé toute la journée. What did the writer do yesterday?", speakText: "Journal : Hier je me suis reposé toute la journée. What did the writer do yesterday?", answer: "Rested all day", wrong: ["Worked all day", "Travelled all day", "Studied all night"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Yesterday I went to Lyon", speakText: "Hier je suis allé à Lyon", answer: "Hier je suis allé à Lyon", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have a headache", speakText: "J'ai mal à la tête", answer: "J'ai mal à la tête", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need a ticket to Lille", speakText: "J'ai besoin d'un billet pour Lille", answer: "J'ai besoin d'un billet pour Lille", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Next week I will rest", speakText: "La semaine prochaine je vais me reposer", answer: "La semaine prochaine je vais me reposer", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hier je suis allé à Lyon", speakText: "Hier je suis allé à Lyon", answer: "Hier je suis allé à Lyon", wrong: [], hint: "Talk about yesterday"),
        ModuleExamPrompt(skill: .speaking, prompt: "J'ai mal à la tête", speakText: "J'ai mal à la tête", answer: "J'ai mal à la tête", wrong: [], hint: "Say how you feel"),
        ModuleExamPrompt(skill: .speaking, prompt: "À quelle heure part le train ?", speakText: "À quelle heure part le train ?", answer: "À quelle heure part le train ?", wrong: [], hint: "Ask about a train time"),
        ModuleExamPrompt(skill: .speaking, prompt: "La semaine prochaine je vais me reposer", speakText: "La semaine prochaine je vais me reposer", answer: "La semaine prochaine je vais me reposer", wrong: [], hint: "Talk about a plan"),
                ]
            case "B2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What is the speaker's view?", speakText: "Je pense que le plan est bon parce qu'il est clair.", answer: "The plan is good because it is clear", wrong: ["The plan is too expensive", "The plan is unclear", "The plan should stop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker add?", speakText: "De plus, nous gagnons du temps.", answer: "They also save time", wrong: ["They lose money", "They need more people", "They cancel the meeting"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker conclude?", speakText: "En résumé, je suis positif.", answer: "The speaker is positive overall", wrong: ["The speaker is unsure", "The speaker disagrees", "The speaker changes the topic"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker question?", speakText: "Je me demande si cela suffit.", answer: "Whether it is enough", wrong: ["Whether it is free", "Whether it is late", "Whether it is closed"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Avis : D'un côté le cours est cher, mais il offre un bon soutien. What is the balanced view?", speakText: "Avis : D'un côté le cours est cher, mais il offre un bon soutien. What is the balanced view?", answer: "The course is expensive but supportive", wrong: ["The course is cheap and weak", "The course is free", "The course has no support"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Message : Je suis d'accord parce que l'exemple est concret. Why agree?", speakText: "Message : Je suis d'accord parce que l'exemple est concret. Why agree?", answer: "The example is concrete", wrong: ["The example is missing", "The price is low", "The writer is tired"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note : Il faut plus de temps, sinon le résultat sera faible. What happens without more time?", speakText: "Note : Il faut plus de temps, sinon le résultat sera faible. What happens without more time?", answer: "The result will be weak", wrong: ["The result will be free", "The meeting will be short", "The plan will be cheap"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Réponse : Je vois le point, mais j'arrive à une autre conclusion. What does the writer do?", speakText: "Réponse : Je vois le point, mais j'arrive à une autre conclusion. What does the writer do?", answer: "Sees the point but concludes differently", wrong: ["Fully agrees", "Ignores the topic", "Asks for a refund"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I think the plan is good because it is clear", speakText: "Je pense que le plan est bon parce qu'il est clair", answer: "Je pense que le plan est bon parce qu'il est clair", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In addition, we save time", speakText: "De plus, nous gagnons du temps", answer: "De plus, nous gagnons du temps", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In summary, I am positive", speakText: "En résumé, je suis positif", answer: "En résumé, je suis positif", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wonder if it is enough", speakText: "Je me demande si cela suffit", answer: "Je me demande si cela suffit", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je pense que le plan est bon parce qu'il est clair", speakText: "Je pense que le plan est bon parce qu'il est clair", answer: "Je pense que le plan est bon parce qu'il est clair", wrong: [], hint: "Give an opinion with a reason"),
        ModuleExamPrompt(skill: .speaking, prompt: "De plus, nous gagnons du temps", speakText: "De plus, nous gagnons du temps", answer: "De plus, nous gagnons du temps", wrong: [], hint: "Add a supporting point"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je suis d'accord", speakText: "Je suis d'accord", answer: "Je suis d'accord", wrong: [], hint: "Agree in a discussion"),
        ModuleExamPrompt(skill: .speaking, prompt: "En résumé, je suis positif", speakText: "En résumé, je suis positif", answer: "En résumé, je suis positif", wrong: [], hint: "Close with a conclusion"),
                ]
            case "C1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What experience does the speaker have?", speakText: "J'ai travaillé avec des clients pendant trois ans.", answer: "Three years with customers", wrong: ["Three months of study", "No work experience", "A short holiday job only"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the assignment about?", speakText: "Le devoir consiste à comparer deux sources.", answer: "Comparing two sources", wrong: ["Booking a trip", "Cooking dinner", "Buying clothes"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What deadline is given?", speakText: "L'échéance est vendredi.", answer: "Friday", wrong: ["Monday", "Tonight", "Next month"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "J'ai besoin de consignes plus claires.", answer: "Clearer instructions", wrong: ["A longer holiday", "A cheaper ticket", "A new phone"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Annonce : Nous cherchons une personne avec de l'expérience en planification. What is required?", speakText: "Annonce : Nous cherchons une personne avec de l'expérience en planification. What is required?", answer: "Planning experience", wrong: ["A driving licence only", "No experience", "A medical degree"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Courriel : Rendez les notes avant le cours. What should be handed in?", speakText: "Courriel : Rendez les notes avant le cours. What should be handed in?", answer: "The notes", wrong: ["The ticket", "The receipt", "The keys"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Guide : Commencez par l'objectif, puis donnez un exemple. How should the text start?", speakText: "Guide : Commencez par l'objectif, puis donnez un exemple. How should the text start?", answer: "With the goal", wrong: ["With a joke", "With a price", "With a greeting only"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Critique : Le travail est soigné, mais le bilan est court. What is the weakness?", speakText: "Critique : Le travail est soigné, mais le bilan est court. What is the weakness?", answer: "The close is short", wrong: ["The work is careless", "The topic is missing", "The notes are lost"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have worked with customers for three years", speakText: "J'ai travaillé avec des clients pendant trois ans", answer: "J'ai travaillé avec des clients pendant trois ans", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The assignment is about comparing two sources", speakText: "Le devoir consiste à comparer deux sources", answer: "Le devoir consiste à comparer deux sources", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The deadline is Friday", speakText: "L'échéance est vendredi", answer: "L'échéance est vendredi", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need clearer instructions", speakText: "J'ai besoin de consignes plus claires", answer: "J'ai besoin de consignes plus claires", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "J'ai travaillé avec des clients pendant trois ans", speakText: "J'ai travaillé avec des clients pendant trois ans", answer: "J'ai travaillé avec des clients pendant trois ans", wrong: [], hint: "Talk about work experience"),
        ModuleExamPrompt(skill: .speaking, prompt: "Le devoir consiste à comparer deux sources", speakText: "Le devoir consiste à comparer deux sources", answer: "Le devoir consiste à comparer deux sources", wrong: [], hint: "Explain an assignment"),
        ModuleExamPrompt(skill: .speaking, prompt: "L'échéance est vendredi", speakText: "L'échéance est vendredi", answer: "L'échéance est vendredi", wrong: [], hint: "State a deadline"),
        ModuleExamPrompt(skill: .speaking, prompt: "J'ai besoin de consignes plus claires", speakText: "J'ai besoin de consignes plus claires", answer: "J'ai besoin de consignes plus claires", wrong: [], hint: "Ask for clearer instructions"),
                ]
            case "C2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker balance the idea?", speakText: "D'un côté c'est cher, de l'autre c'est utile.", answer: "It is expensive but useful", wrong: ["It is cheap and useless", "It is free", "It is only expensive"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say the result depends on?", speakText: "Cela dépend de la situation.", answer: "The situation", wrong: ["The weather only", "The price only", "The colour"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker claim is true?", speakText: "En fait, c'est simple.", answer: "In fact it is simple", wrong: ["In fact it is impossible", "In fact it is illegal", "In fact it is late"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker reply?", speakText: "Je veux répondre à cela avec un exemple.", answer: "By answering with an example", wrong: ["By changing the subject", "By ending the talk", "By asking for a price"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Essai : L'affirmation ne tient que si l'on ignore le coût. When does the claim hold?", speakText: "Essai : L'affirmation ne tient que si l'on ignore le coût. When does the claim hold?", answer: "Only if cost is ignored", wrong: ["Always", "Never", "Only on Friday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Critique : Le texte est précis, mais la preuve est faible. What is weak?", speakText: "Critique : Le texte est précis, mais la preuve est faible. What is weak?", answer: "The evidence", wrong: ["The title", "The greeting", "The date"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note : L'autre partie a raison sur un point, mais la conclusion ne suit pas. What does not follow?", speakText: "Note : L'autre partie a raison sur un point, mais la conclusion ne suit pas. What does not follow?", answer: "The conclusion", wrong: ["The greeting", "The price", "The timetable"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Fin : Mon bilan est court et clair. How is the close described?", speakText: "Fin : Mon bilan est court et clair. How is the close described?", answer: "Short and clear", wrong: ["Long and vague", "Angry", "Missing"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: On the one hand it is expensive, on the other hand it is useful", speakText: "D'un côté c'est cher, de l'autre c'est utile", answer: "D'un côté c'est cher, de l'autre c'est utile", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: It depends on the situation", speakText: "Cela dépend de la situation", answer: "Cela dépend de la situation", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In fact it is simple", speakText: "En fait, c'est simple", answer: "En fait, c'est simple", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to answer that with an example", speakText: "Je veux répondre à cela avec un exemple", answer: "Je veux répondre à cela avec un exemple", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "D'un côté c'est cher, de l'autre c'est utile", speakText: "D'un côté c'est cher, de l'autre c'est utile", answer: "D'un côté c'est cher, de l'autre c'est utile", wrong: [], hint: "Balance two sides"),
        ModuleExamPrompt(skill: .speaking, prompt: "Cela dépend de la situation", speakText: "Cela dépend de la situation", answer: "Cela dépend de la situation", wrong: [], hint: "Qualify a claim"),
        ModuleExamPrompt(skill: .speaking, prompt: "En fait, c'est simple", speakText: "En fait, c'est simple", answer: "En fait, c'est simple", wrong: [], hint: "Correct a mistaken view"),
        ModuleExamPrompt(skill: .speaking, prompt: "Je veux répondre à cela avec un exemple", speakText: "Je veux répondre à cela avec un exemple", answer: "Je veux répondre à cela avec un exemple", wrong: [], hint: "Reply with evidence"),
                ]
            default:
                return []
            }
        case "german":
            switch level {
            case "A1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Guten Morgen.", answer: "Good morning", wrong: ["Good night", "Goodbye", "Thank you"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Ich heiße Lea.", answer: "My name is Lea", wrong: ["I live here", "See you later", "I am hungry"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask for?", speakText: "Einen Kaffee, bitte.", answer: "A coffee, please", wrong: ["A ticket, please", "The bill, please", "A bag, please"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask?", speakText: "Wie viele?", answer: "How many?", wrong: ["How much?", "Where is it?", "What time?"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Schild: OFFEN. What does the sign say?", speakText: "Schild: OFFEN. What does the sign say?", answer: "Open", wrong: ["Closed", "Exit", "Sale"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notiz: Ich wohne hier. What does it mean?", speakText: "Notiz: Ich wohne hier. What does it mean?", answer: "I live here", wrong: ["I work here", "I eat here", "I wait here"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Karte: Familie: Mama und Papa. Who is named?", speakText: "Karte: Familie: Mama und Papa. Who is named?", answer: "Mum and dad", wrong: ["A friend", "A teacher", "A doctor"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Karte: Suppe 4 €. What can you buy?", speakText: "Karte: Suppe 4 €. What can you buy?", answer: "Soup", wrong: ["Bread", "Milk", "Rice"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the German for: thank you", speakText: "Danke", answer: "Danke", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the German for: goodbye", speakText: "Tschüss", answer: "Tschüss", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the German for: I live here", speakText: "Ich wohne hier", answer: "Ich wohne hier", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write the German for: a coffee, please", speakText: "Einen Kaffee, bitte", answer: "Einen Kaffee, bitte", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hallo", speakText: "Hallo", answer: "Hallo", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich heiße Sam", speakText: "Ich heiße Sam", answer: "Ich heiße Sam", wrong: [], hint: "Introduce yourself"),
        ModuleExamPrompt(skill: .speaking, prompt: "Danke", speakText: "Danke", answer: "Danke", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich wohne hier", speakText: "Ich wohne hier", answer: "Ich wohne hier", wrong: [], hint: "Say where you live"),
                ]
            case "A2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker do first?", speakText: "Zuerst wache ich auf, dann esse ich.", answer: "Wakes up, then eats", wrong: ["Goes to work first", "Sleeps all day", "Cooks dinner first"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Where is the station?", speakText: "Der Bahnhof ist links.", answer: "On the left", wrong: ["On the right", "Behind the shop", "Far away"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker want to buy?", speakText: "Ich möchte Brot kaufen.", answer: "Bread", wrong: ["Shoes", "A ticket", "A book"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "When will they meet?", speakText: "Wir sehen uns am Montag.", answer: "On Monday", wrong: ["Tonight", "On Friday", "Next year"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Hinweis: Der Laden öffnet um neun. When does the shop open?", speakText: "Hinweis: Der Laden öffnet um neun. When does the shop open?", answer: "At nine", wrong: ["At eight", "At noon", "At six"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nachricht: Heute Abend bin ich zu Hause. Where is the writer tonight?", speakText: "Nachricht: Heute Abend bin ich zu Hause. Where is the writer tonight?", answer: "At home", wrong: ["At work", "At school", "On a train"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Schild: Gehen Sie geradeaus bis zum Platz. Where should you walk?", speakText: "Schild: Gehen Sie geradeaus bis zum Platz. Where should you walk?", answer: "Straight on to the square", wrong: ["Back to the station", "Into the shop", "Up the stairs"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: Am Samstag gehe ich einkaufen. What will the writer do on Saturday?", speakText: "Plan: Am Samstag gehe ich einkaufen. What will the writer do on Saturday?", answer: "Go shopping", wrong: ["Travel abroad", "Visit a doctor", "Start a new job"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wake up early", speakText: "Ich wache früh auf", answer: "Ich wache früh auf", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The station is on the left", speakText: "Der Bahnhof ist links", answer: "Der Bahnhof ist links", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to buy bread", speakText: "Ich möchte Brot kaufen", answer: "Ich möchte Brot kaufen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: See you on Monday", speakText: "Wir sehen uns am Montag", answer: "Wir sehen uns am Montag", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich wache früh auf", speakText: "Ich wache früh auf", answer: "Ich wache früh auf", wrong: [], hint: "Talk about your morning"),
        ModuleExamPrompt(skill: .speaking, prompt: "Wo ist der Bahnhof?", speakText: "Wo ist der Bahnhof?", answer: "Wo ist der Bahnhof?", wrong: [], hint: "Ask where the station is"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich möchte Brot kaufen", speakText: "Ich möchte Brot kaufen", answer: "Ich möchte Brot kaufen", wrong: [], hint: "Ask to buy bread"),
        ModuleExamPrompt(skill: .speaking, prompt: "Wir sehen uns am Montag", speakText: "Wir sehen uns am Montag", answer: "Wir sehen uns am Montag", wrong: [], hint: "Make a simple plan"),
                ]
            case "B1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What happened yesterday?", speakText: "Gestern bin ich nach Köln gefahren.", answer: "The speaker travelled to Cologne", wrong: ["The speaker stayed home", "The speaker lost a bag", "The speaker started work"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the problem?", speakText: "Ich habe Kopfschmerzen.", answer: "A headache", wrong: ["A late train", "A lost ticket", "A closed shop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Ich brauche eine Fahrkarte nach Bremen.", answer: "A ticket to Bremen", wrong: ["A hotel room", "A doctor", "A map"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What will the speaker do next week?", speakText: "Nächste Woche werde ich mich ausruhen.", answer: "Rest next week", wrong: ["Travel next week", "Work every day", "Move house"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "E-Mail: Der Zug hat zwanzig Minuten Verspätung. What is wrong?", speakText: "E-Mail: Der Zug hat zwanzig Minuten Verspätung. What is wrong?", answer: "The train is 20 minutes late", wrong: ["The train is cancelled", "The ticket is lost", "The station is closed"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notiz: Ich bleibe zu Hause, weil ich krank bin. Why stay home?", speakText: "Notiz: Ich bleibe zu Hause, weil ich krank bin. Why stay home?", answer: "The writer is ill", wrong: ["The writer is busy", "The writer is travelling", "The writer is shopping"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: Zuerst buche ich die Fahrkarte, dann packe ich. What comes first?", speakText: "Plan: Zuerst buche ich die Fahrkarte, dann packe ich. What comes first?", answer: "Book the ticket", wrong: ["Pack the bag", "Call a doctor", "Buy food"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Tagebuch: Gestern habe ich den ganzen Tag geruht. What did the writer do yesterday?", speakText: "Tagebuch: Gestern habe ich den ganzen Tag geruht. What did the writer do yesterday?", answer: "Rested all day", wrong: ["Worked all day", "Travelled all day", "Studied all night"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Yesterday I travelled to Cologne", speakText: "Gestern bin ich nach Köln gefahren", answer: "Gestern bin ich nach Köln gefahren", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have a headache", speakText: "Ich habe Kopfschmerzen", answer: "Ich habe Kopfschmerzen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need a ticket to Bremen", speakText: "Ich brauche eine Fahrkarte nach Bremen", answer: "Ich brauche eine Fahrkarte nach Bremen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Next week I will rest", speakText: "Nächste Woche werde ich mich ausruhen", answer: "Nächste Woche werde ich mich ausruhen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Gestern bin ich nach Köln gefahren", speakText: "Gestern bin ich nach Köln gefahren", answer: "Gestern bin ich nach Köln gefahren", wrong: [], hint: "Talk about yesterday"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich habe Kopfschmerzen", speakText: "Ich habe Kopfschmerzen", answer: "Ich habe Kopfschmerzen", wrong: [], hint: "Say how you feel"),
        ModuleExamPrompt(skill: .speaking, prompt: "Wann fährt der Zug?", speakText: "Wann fährt der Zug?", answer: "Wann fährt der Zug?", wrong: [], hint: "Ask about a train time"),
        ModuleExamPrompt(skill: .speaking, prompt: "Nächste Woche werde ich mich ausruhen", speakText: "Nächste Woche werde ich mich ausruhen", answer: "Nächste Woche werde ich mich ausruhen", wrong: [], hint: "Talk about a plan"),
                ]
            case "B2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What is the speaker's view?", speakText: "Ich finde den Plan gut, weil er klar ist.", answer: "The plan is good because it is clear", wrong: ["The plan is too expensive", "The plan is unclear", "The plan should stop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker add?", speakText: "Außerdem sparen wir Zeit.", answer: "They also save time", wrong: ["They lose money", "They need more people", "They cancel the meeting"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker conclude?", speakText: "Zusammenfassend bin ich positiv.", answer: "The speaker is positive overall", wrong: ["The speaker is unsure", "The speaker disagrees", "The speaker changes the topic"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker question?", speakText: "Ich frage mich, ob das reicht.", answer: "Whether it is enough", wrong: ["Whether it is free", "Whether it is late", "Whether it is closed"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Kommentar: Einerseits ist der Kurs teuer, aber er bietet gute Hilfe. What is the balanced view?", speakText: "Kommentar: Einerseits ist der Kurs teuer, aber er bietet gute Hilfe. What is the balanced view?", answer: "The course is expensive but supportive", wrong: ["The course is cheap and weak", "The course is free", "The course has no support"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Nachricht: Ich stimme zu, weil das Beispiel konkret ist. Why agree?", speakText: "Nachricht: Ich stimme zu, weil das Beispiel konkret ist. Why agree?", answer: "The example is concrete", wrong: ["The example is missing", "The price is low", "The writer is tired"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notiz: Wir brauchen mehr Zeit, sonst wird das Ergebnis schwach. What happens without more time?", speakText: "Notiz: Wir brauchen mehr Zeit, sonst wird das Ergebnis schwach. What happens without more time?", answer: "The result will be weak", wrong: ["The result will be free", "The meeting will be short", "The plan will be cheap"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Antwort: Ich sehe den Punkt, aber ich komme zu einem anderen Schluss. What does the writer do?", speakText: "Antwort: Ich sehe den Punkt, aber ich komme zu einem anderen Schluss. What does the writer do?", answer: "Sees the point but concludes differently", wrong: ["Fully agrees", "Ignores the topic", "Asks for a refund"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I think the plan is good because it is clear", speakText: "Ich finde den Plan gut, weil er klar ist", answer: "Ich finde den Plan gut, weil er klar ist", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In addition, we save time", speakText: "Außerdem sparen wir Zeit", answer: "Außerdem sparen wir Zeit", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In summary, I am positive", speakText: "Zusammenfassend bin ich positiv", answer: "Zusammenfassend bin ich positiv", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wonder if it is enough", speakText: "Ich frage mich, ob das reicht", answer: "Ich frage mich, ob das reicht", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich finde den Plan gut, weil er klar ist", speakText: "Ich finde den Plan gut, weil er klar ist", answer: "Ich finde den Plan gut, weil er klar ist", wrong: [], hint: "Give an opinion with a reason"),
        ModuleExamPrompt(skill: .speaking, prompt: "Außerdem sparen wir Zeit", speakText: "Außerdem sparen wir Zeit", answer: "Außerdem sparen wir Zeit", wrong: [], hint: "Add a supporting point"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich stimme zu", speakText: "Ich stimme zu", answer: "Ich stimme zu", wrong: [], hint: "Agree in a discussion"),
        ModuleExamPrompt(skill: .speaking, prompt: "Zusammenfassend bin ich positiv", speakText: "Zusammenfassend bin ich positiv", answer: "Zusammenfassend bin ich positiv", wrong: [], hint: "Close with a conclusion"),
                ]
            case "C1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What experience does the speaker have?", speakText: "Ich habe drei Jahre mit Kunden gearbeitet.", answer: "Three years with customers", wrong: ["Three months of study", "No work experience", "A short holiday job only"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the assignment about?", speakText: "Die Aufgabe ist, zwei Quellen zu vergleichen.", answer: "Comparing two sources", wrong: ["Booking a trip", "Cooking dinner", "Buying clothes"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What deadline is given?", speakText: "Der Abgabetermin ist am Freitag.", answer: "Friday", wrong: ["Monday", "Tonight", "Next month"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "Ich brauche klarere Anweisungen.", answer: "Clearer instructions", wrong: ["A longer holiday", "A cheaper ticket", "A new phone"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Anzeige: Wir suchen jemanden mit Erfahrung in Planung. What is required?", speakText: "Anzeige: Wir suchen jemanden mit Erfahrung in Planung. What is required?", answer: "Planning experience", wrong: ["A driving licence only", "No experience", "A medical degree"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "E-Mail: Geben Sie die Notizen vor der Vorlesung ab. What should be handed in?", speakText: "E-Mail: Geben Sie die Notizen vor der Vorlesung ab. What should be handed in?", answer: "The notes", wrong: ["The ticket", "The receipt", "The keys"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Leitfaden: Beginnen Sie mit dem Ziel und geben Sie dann ein Beispiel. How should the text start?", speakText: "Leitfaden: Beginnen Sie mit dem Ziel und geben Sie dann ein Beispiel. How should the text start?", answer: "With the goal", wrong: ["With a joke", "With a price", "With a greeting only"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Kritik: Die Arbeit ist sorgfältig, aber das Fazit ist kurz. What is the weakness?", speakText: "Kritik: Die Arbeit ist sorgfältig, aber das Fazit ist kurz. What is the weakness?", answer: "The close is short", wrong: ["The work is careless", "The topic is missing", "The notes are lost"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have worked with customers for three years", speakText: "Ich habe drei Jahre mit Kunden gearbeitet", answer: "Ich habe drei Jahre mit Kunden gearbeitet", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The assignment is about comparing two sources", speakText: "Die Aufgabe ist, zwei Quellen zu vergleichen", answer: "Die Aufgabe ist, zwei Quellen zu vergleichen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The deadline is Friday", speakText: "Der Abgabetermin ist am Freitag", answer: "Der Abgabetermin ist am Freitag", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need clearer instructions", speakText: "Ich brauche klarere Anweisungen", answer: "Ich brauche klarere Anweisungen", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich habe drei Jahre mit Kunden gearbeitet", speakText: "Ich habe drei Jahre mit Kunden gearbeitet", answer: "Ich habe drei Jahre mit Kunden gearbeitet", wrong: [], hint: "Talk about work experience"),
        ModuleExamPrompt(skill: .speaking, prompt: "Die Aufgabe ist, zwei Quellen zu vergleichen", speakText: "Die Aufgabe ist, zwei Quellen zu vergleichen", answer: "Die Aufgabe ist, zwei Quellen zu vergleichen", wrong: [], hint: "Explain an assignment"),
        ModuleExamPrompt(skill: .speaking, prompt: "Der Abgabetermin ist am Freitag", speakText: "Der Abgabetermin ist am Freitag", answer: "Der Abgabetermin ist am Freitag", wrong: [], hint: "State a deadline"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich brauche klarere Anweisungen", speakText: "Ich brauche klarere Anweisungen", answer: "Ich brauche klarere Anweisungen", wrong: [], hint: "Ask for clearer instructions"),
                ]
            case "C2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker balance the idea?", speakText: "Einerseits ist es teuer, andererseits ist es nützlich.", answer: "It is expensive but useful", wrong: ["It is cheap and useless", "It is free", "It is only expensive"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say the result depends on?", speakText: "Das hängt von der Situation ab.", answer: "The situation", wrong: ["The weather only", "The price only", "The colour"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker claim is true?", speakText: "Tatsächlich ist es einfach.", answer: "In fact it is simple", wrong: ["In fact it is impossible", "In fact it is illegal", "In fact it is late"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker reply?", speakText: "Ich möchte darauf mit einem Beispiel erwidern.", answer: "By answering with an example", wrong: ["By changing the subject", "By ending the talk", "By asking for a price"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Aufsatz: Die Behauptung gilt nur, wenn man die Kosten ignoriert. When does the claim hold?", speakText: "Aufsatz: Die Behauptung gilt nur, wenn man die Kosten ignoriert. When does the claim hold?", answer: "Only if cost is ignored", wrong: ["Always", "Never", "Only on Friday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Kritik: Der Text ist genau, aber der Beleg ist schwach. What is weak?", speakText: "Kritik: Der Text ist genau, aber der Beleg ist schwach. What is weak?", answer: "The evidence", wrong: ["The title", "The greeting", "The date"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notiz: Die Gegenseite hat in einem Punkt recht, aber der Schluss folgt nicht. What does not follow?", speakText: "Notiz: Die Gegenseite hat in einem Punkt recht, aber der Schluss folgt nicht. What does not follow?", answer: "The conclusion", wrong: ["The greeting", "The price", "The timetable"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Schluss: Mein Fazit ist kurz und klar. How is the close described?", speakText: "Schluss: Mein Fazit ist kurz und klar. How is the close described?", answer: "Short and clear", wrong: ["Long and vague", "Angry", "Missing"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: On the one hand it is expensive, on the other hand it is useful", speakText: "Einerseits ist es teuer, andererseits ist es nützlich", answer: "Einerseits ist es teuer, andererseits ist es nützlich", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: It depends on the situation", speakText: "Das hängt von der Situation ab", answer: "Das hängt von der Situation ab", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In fact it is simple", speakText: "Tatsächlich ist es einfach", answer: "Tatsächlich ist es einfach", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to answer that with an example", speakText: "Ich möchte darauf mit einem Beispiel erwidern", answer: "Ich möchte darauf mit einem Beispiel erwidern", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Einerseits ist es teuer, andererseits ist es nützlich", speakText: "Einerseits ist es teuer, andererseits ist es nützlich", answer: "Einerseits ist es teuer, andererseits ist es nützlich", wrong: [], hint: "Balance two sides"),
        ModuleExamPrompt(skill: .speaking, prompt: "Das hängt von der Situation ab", speakText: "Das hängt von der Situation ab", answer: "Das hängt von der Situation ab", wrong: [], hint: "Qualify a claim"),
        ModuleExamPrompt(skill: .speaking, prompt: "Tatsächlich ist es einfach", speakText: "Tatsächlich ist es einfach", answer: "Tatsächlich ist es einfach", wrong: [], hint: "Correct a mistaken view"),
        ModuleExamPrompt(skill: .speaking, prompt: "Ich möchte darauf mit einem Beispiel erwidern", speakText: "Ich möchte darauf mit einem Beispiel erwidern", answer: "Ich möchte darauf mit einem Beispiel erwidern", wrong: [], hint: "Reply with evidence"),
                ]
            default:
                return []
            }
        case "ielts_english":
            switch level {
            case "A1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "Good morning.", answer: "A morning greeting", wrong: ["A night greeting", "A goodbye", "Thanks"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say?", speakText: "My name is Lea.", answer: "An introduction", wrong: ["A request for food", "A direction", "A complaint"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask for?", speakText: "A coffee, please.", answer: "A coffee", wrong: ["A ticket", "The bill", "A bag"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker ask?", speakText: "How many?", answer: "A number", wrong: ["A price only", "A place", "A time"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Sign: OPEN. What does the sign say?", speakText: "Sign: OPEN. What does the sign say?", answer: "The place is open", wrong: ["The place is closed", "This is the exit", "There is a sale"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: I live here. What does it mean?", speakText: "Note: I live here. What does it mean?", answer: "The writer lives in this place", wrong: ["The writer works here", "The writer eats here", "The writer is waiting"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Card: Family: mum and dad. Who is named?", speakText: "Card: Family: mum and dad. Who is named?", answer: "Mum and dad", wrong: ["A friend", "A teacher", "A doctor"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Menu: Soup £4. What can you buy?", speakText: "Menu: Soup £4. What can you buy?", answer: "Soup", wrong: ["Bread", "Milk", "Rice"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: thank you", speakText: "Thank you", answer: "Thank you", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: goodbye", speakText: "Goodbye", answer: "Goodbye", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I live here", speakText: "I live here", answer: "I live here", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: a coffee, please", speakText: "A coffee, please", answer: "A coffee, please", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Hello", speakText: "Hello", answer: "Hello", wrong: [], hint: "Say hello"),
        ModuleExamPrompt(skill: .speaking, prompt: "My name is Sam", speakText: "My name is Sam", answer: "My name is Sam", wrong: [], hint: "Introduce yourself"),
        ModuleExamPrompt(skill: .speaking, prompt: "Thank you", speakText: "Thank you", answer: "Thank you", wrong: [], hint: "Say thank you"),
        ModuleExamPrompt(skill: .speaking, prompt: "I live here", speakText: "I live here", answer: "I live here", wrong: [], hint: "Say where you live"),
                ]
            case "A2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker do first?", speakText: "First I wake up, then I eat.", answer: "Wakes up, then eats", wrong: ["Goes to work first", "Sleeps all day", "Cooks dinner first"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "Where is the station?", speakText: "The station is on the left.", answer: "On the left", wrong: ["On the right", "Behind the shop", "Far away"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker want to buy?", speakText: "I want to buy bread.", answer: "Bread", wrong: ["Shoes", "A ticket", "A book"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "When will they meet?", speakText: "See you on Monday.", answer: "On Monday", wrong: ["Tonight", "On Friday", "Next year"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Notice: The shop opens at nine. When does the shop open?", speakText: "Notice: The shop opens at nine. When does the shop open?", answer: "At nine", wrong: ["At eight", "At noon", "At six"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Message: I am at home tonight. Where is the writer tonight?", speakText: "Message: I am at home tonight. Where is the writer tonight?", answer: "At home", wrong: ["At work", "At school", "On a train"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Sign: Go straight on to the square. Where should you walk?", speakText: "Sign: Go straight on to the square. Where should you walk?", answer: "Straight on to the square", wrong: ["Back to the station", "Into the shop", "Up the stairs"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: On Saturday I am going shopping. What will the writer do on Saturday?", speakText: "Plan: On Saturday I am going shopping. What will the writer do on Saturday?", answer: "Go shopping", wrong: ["Travel abroad", "Visit a doctor", "Start a new job"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wake up early", speakText: "I wake up early", answer: "I wake up early", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The station is on the left", speakText: "The station is on the left", answer: "The station is on the left", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to buy bread", speakText: "I want to buy bread", answer: "I want to buy bread", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: See you on Monday", speakText: "See you on Monday", answer: "See you on Monday", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "I wake up early", speakText: "I wake up early", answer: "I wake up early", wrong: [], hint: "Talk about your morning"),
        ModuleExamPrompt(skill: .speaking, prompt: "Where is the station?", speakText: "Where is the station?", answer: "Where is the station?", wrong: [], hint: "Ask where the station is"),
        ModuleExamPrompt(skill: .speaking, prompt: "I want to buy bread", speakText: "I want to buy bread", answer: "I want to buy bread", wrong: [], hint: "Ask to buy bread"),
        ModuleExamPrompt(skill: .speaking, prompt: "See you on Monday", speakText: "See you on Monday", answer: "See you on Monday", wrong: [], hint: "Make a simple plan"),
                ]
            case "B1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What happened yesterday?", speakText: "Yesterday I travelled to York.", answer: "The speaker travelled to York", wrong: ["The speaker stayed home", "The speaker lost a bag", "The speaker started work"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the problem?", speakText: "I have a headache.", answer: "A headache", wrong: ["A late train", "A lost ticket", "A closed shop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "I need a ticket to Leeds.", answer: "A ticket to Leeds", wrong: ["A hotel room", "A doctor", "A map"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What will the speaker do next week?", speakText: "Next week I am going to rest.", answer: "Rest next week", wrong: ["Travel next week", "Work every day", "Move house"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Email: The train is twenty minutes late. What is wrong?", speakText: "Email: The train is twenty minutes late. What is wrong?", answer: "The train is 20 minutes late", wrong: ["The train is cancelled", "The ticket is lost", "The station is closed"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: I am staying home because I am ill. Why stay home?", speakText: "Note: I am staying home because I am ill. Why stay home?", answer: "The writer is ill", wrong: ["The writer is busy", "The writer is travelling", "The writer is shopping"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Plan: First I book the ticket, then I pack. What comes first?", speakText: "Plan: First I book the ticket, then I pack. What comes first?", answer: "Book the ticket", wrong: ["Pack the bag", "Call a doctor", "Buy food"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Diary: Yesterday I rested all day. What did the writer do yesterday?", speakText: "Diary: Yesterday I rested all day. What did the writer do yesterday?", answer: "Rested all day", wrong: ["Worked all day", "Travelled all day", "Studied all night"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Yesterday I travelled to York", speakText: "Yesterday I travelled to York", answer: "Yesterday I travelled to York", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have a headache", speakText: "I have a headache", answer: "I have a headache", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need a ticket to Leeds", speakText: "I need a ticket to Leeds", answer: "I need a ticket to Leeds", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: Next week I am going to rest", speakText: "Next week I am going to rest", answer: "Next week I am going to rest", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "Yesterday I travelled to York", speakText: "Yesterday I travelled to York", answer: "Yesterday I travelled to York", wrong: [], hint: "Talk about yesterday"),
        ModuleExamPrompt(skill: .speaking, prompt: "I have a headache", speakText: "I have a headache", answer: "I have a headache", wrong: [], hint: "Say how you feel"),
        ModuleExamPrompt(skill: .speaking, prompt: "What time does the train leave?", speakText: "What time does the train leave?", answer: "What time does the train leave?", wrong: [], hint: "Ask about a train time"),
        ModuleExamPrompt(skill: .speaking, prompt: "Next week I am going to rest", speakText: "Next week I am going to rest", answer: "Next week I am going to rest", wrong: [], hint: "Talk about a plan"),
                ]
            case "B2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What is the speaker's view?", speakText: "I think the plan is good because it is clear.", answer: "The plan is good because it is clear", wrong: ["The plan is too expensive", "The plan is unclear", "The plan should stop"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker add?", speakText: "In addition, we save time.", answer: "They also save time", wrong: ["They lose money", "They need more people", "They cancel the meeting"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker conclude?", speakText: "In summary, I am positive.", answer: "The speaker is positive overall", wrong: ["The speaker is unsure", "The speaker disagrees", "The speaker changes the topic"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker question?", speakText: "I wonder if it is enough.", answer: "Whether it is enough", wrong: ["Whether it is free", "Whether it is late", "Whether it is closed"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Comment: On the one hand the course is expensive, but it gives good support. What is the balanced view?", speakText: "Comment: On the one hand the course is expensive, but it gives good support. What is the balanced view?", answer: "The course is expensive but supportive", wrong: ["The course is cheap and weak", "The course is free", "The course has no support"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Post: I agree because the example is concrete. Why agree?", speakText: "Post: I agree because the example is concrete. Why agree?", answer: "The example is concrete", wrong: ["The example is missing", "The price is low", "The writer is tired"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: We need more time, otherwise the result will be weak. What happens without more time?", speakText: "Note: We need more time, otherwise the result will be weak. What happens without more time?", answer: "The result will be weak", wrong: ["The result will be free", "The meeting will be short", "The plan will be cheap"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Reply: I see the point, but I reach a different conclusion. What does the writer do?", speakText: "Reply: I see the point, but I reach a different conclusion. What does the writer do?", answer: "Sees the point but concludes differently", wrong: ["Fully agrees", "Ignores the topic", "Asks for a refund"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I think the plan is good because it is clear", speakText: "I think the plan is good because it is clear", answer: "I think the plan is good because it is clear", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In addition, we save time", speakText: "In addition, we save time", answer: "In addition, we save time", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In summary, I am positive", speakText: "In summary, I am positive", answer: "In summary, I am positive", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I wonder if it is enough", speakText: "I wonder if it is enough", answer: "I wonder if it is enough", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "I think the plan is good because it is clear", speakText: "I think the plan is good because it is clear", answer: "I think the plan is good because it is clear", wrong: [], hint: "Give an opinion with a reason"),
        ModuleExamPrompt(skill: .speaking, prompt: "In addition, we save time", speakText: "In addition, we save time", answer: "In addition, we save time", wrong: [], hint: "Add a supporting point"),
        ModuleExamPrompt(skill: .speaking, prompt: "I agree", speakText: "I agree", answer: "I agree", wrong: [], hint: "Agree in a discussion"),
        ModuleExamPrompt(skill: .speaking, prompt: "In summary, I am positive", speakText: "In summary, I am positive", answer: "In summary, I am positive", wrong: [], hint: "Close with a conclusion"),
                ]
            case "C1":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "What experience does the speaker have?", speakText: "I have worked with customers for three years.", answer: "Three years with customers", wrong: ["Three months of study", "No work experience", "A short holiday job only"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What is the assignment about?", speakText: "The assignment is to compare two sources.", answer: "Comparing two sources", wrong: ["Booking a trip", "Cooking dinner", "Buying clothes"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What deadline is given?", speakText: "The due date is Friday.", answer: "Friday", wrong: ["Monday", "Tonight", "Next month"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker need?", speakText: "I need clearer instructions.", answer: "Clearer instructions", wrong: ["A longer holiday", "A cheaper ticket", "A new phone"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Advert: We need someone with planning experience. What is required?", speakText: "Advert: We need someone with planning experience. What is required?", answer: "Planning experience", wrong: ["A driving licence only", "No experience", "A medical degree"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Email: Hand in the notes before the lecture. What should be handed in?", speakText: "Email: Hand in the notes before the lecture. What should be handed in?", answer: "The notes", wrong: ["The ticket", "The receipt", "The keys"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Guide: Start with the goal, then give an example. How should the text start?", speakText: "Guide: Start with the goal, then give an example. How should the text start?", answer: "With the goal", wrong: ["With a joke", "With a price", "With a greeting only"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Review: The work is careful, but the closing is short. What is the weakness?", speakText: "Review: The work is careful, but the closing is short. What is the weakness?", answer: "The close is short", wrong: ["The work is careless", "The topic is missing", "The notes are lost"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I have worked with customers for three years", speakText: "I have worked with customers for three years", answer: "I have worked with customers for three years", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The assignment is to compare two sources", speakText: "The assignment is to compare two sources", answer: "The assignment is to compare two sources", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: The due date is Friday", speakText: "The due date is Friday", answer: "The due date is Friday", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I need clearer instructions", speakText: "I need clearer instructions", answer: "I need clearer instructions", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "I have worked with customers for three years", speakText: "I have worked with customers for three years", answer: "I have worked with customers for three years", wrong: [], hint: "Talk about work experience"),
        ModuleExamPrompt(skill: .speaking, prompt: "The assignment is to compare two sources", speakText: "The assignment is to compare two sources", answer: "The assignment is to compare two sources", wrong: [], hint: "Explain an assignment"),
        ModuleExamPrompt(skill: .speaking, prompt: "The due date is Friday", speakText: "The due date is Friday", answer: "The due date is Friday", wrong: [], hint: "State a deadline"),
        ModuleExamPrompt(skill: .speaking, prompt: "I need clearer instructions", speakText: "I need clearer instructions", answer: "I need clearer instructions", wrong: [], hint: "Ask for clearer instructions"),
                ]
            case "C2":
                return [
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker balance the idea?", speakText: "On the one hand it is expensive; on the other hand it is useful.", answer: "It is expensive but useful", wrong: ["It is cheap and useless", "It is free", "It is only expensive"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker say the result depends on?", speakText: "It depends on the situation.", answer: "The situation", wrong: ["The weather only", "The price only", "The colour"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "What does the speaker claim is true?", speakText: "In fact it is simple.", answer: "In fact it is simple", wrong: ["In fact it is impossible", "In fact it is illegal", "In fact it is late"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .listening, prompt: "How does the speaker reply?", speakText: "I want to answer that with an example.", answer: "By answering with an example", wrong: ["By changing the subject", "By ending the talk", "By asking for a price"], hint: "Listen, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Essay: The claim holds only if cost is ignored. When does the claim hold?", speakText: "Essay: The claim holds only if cost is ignored. When does the claim hold?", answer: "Only if cost is ignored", wrong: ["Always", "Never", "Only on Friday"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Review: The text is precise, but the evidence is thin. What is thin?", speakText: "Review: The text is precise, but the evidence is thin. What is thin?", answer: "The evidence", wrong: ["The title", "The greeting", "The date"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Note: The other side has a point, but the conclusion does not follow. What does not follow?", speakText: "Note: The other side has a point, but the conclusion does not follow. What does not follow?", answer: "The conclusion", wrong: ["The greeting", "The price", "The timetable"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .reading, prompt: "Close: My closing is short and clear. How is the close described?", speakText: "Close: My closing is short and clear. How is the close described?", answer: "Short and clear", wrong: ["Long and vague", "Angry", "Missing"], hint: "Read, then choose"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: On the one hand it is expensive, on the other hand it is useful", speakText: "On the one hand it is expensive, on the other hand it is useful", answer: "On the one hand it is expensive, on the other hand it is useful", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: It depends on the situation", speakText: "It depends on the situation", answer: "It depends on the situation", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: In fact it is simple", speakText: "In fact it is simple", answer: "In fact it is simple", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .writing, prompt: "Write: I want to answer that with an example", speakText: "I want to answer that with an example", answer: "I want to answer that with an example", wrong: [], hint: "Write the answer"),
        ModuleExamPrompt(skill: .speaking, prompt: "On the one hand it is expensive, on the other hand it is useful", speakText: "On the one hand it is expensive, on the other hand it is useful", answer: "On the one hand it is expensive, on the other hand it is useful", wrong: [], hint: "Balance two sides"),
        ModuleExamPrompt(skill: .speaking, prompt: "It depends on the situation", speakText: "It depends on the situation", answer: "It depends on the situation", wrong: [], hint: "Qualify a claim"),
        ModuleExamPrompt(skill: .speaking, prompt: "In fact it is simple", speakText: "In fact it is simple", answer: "In fact it is simple", wrong: [], hint: "Correct a mistaken view"),
        ModuleExamPrompt(skill: .speaking, prompt: "I want to answer that with an example", speakText: "I want to answer that with an example", answer: "I want to answer that with an example", wrong: [], hint: "Reply with evidence"),
                ]
            default:
                return []
            }
        default:
            return prompts(courseId: "swedish", level: level)
        }
    }
}
