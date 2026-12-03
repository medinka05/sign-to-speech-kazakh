function V = vocabulary()
% list of the 20 signs of the project
% key is the name used in file names, then the kazakh text that piper says, hands is 1 or 2
% save this file as utf-8 so the kazakh letters stay correct

data = {
%  id, key, kazakh text, english, type, hands
    1, "A",              "А",              "letter A",           "static",  1
    2, "AE",             "Ә",              "letter AE",          "static",  1
    3, "B",              "Б",              "letter B",           "static",  1
    4, "V",              "В",              "letter V",           "static",  1
    5, "rakhmet",        "Рақмет",         "thank you",          "dynamic", 1
    6, "ia",             "Иә",             "yes",                "dynamic", 1
    7, "zhoq",           "Жоқ",            "no",                 "dynamic", 1
    8, "bilu",           "Білу",           "to know",            "dynamic", 1
    9, "zhas",           "Жас",            "young / age",        "dynamic", 1
   10, "zhiyrma",        "Жиырма",         "twenty",             "dynamic", 1
   11, "zhuz",           "Жүз",            "hundred",            "dynamic", 1
   12, "qaida",          "Қайда?",         "where?",             "dynamic", 1
   13, "qashan",         "Қашан?",         "when?",              "dynamic", 1
   14, "salemetsiz_be",  "Сәлеметсіз бе",  "hello",              "dynamic", 2
   15, "sau_bolynyz",    "Сау болыңыз",    "goodbye",            "dynamic", 2
   16, "menin_atym",     "Менің атым",     "my name is",         "dynamic", 2
   17, "atynyz_kim",     "Атыңыз кім?",    "what is your name?", "dynamic", 2
   18, "ne",             "Не?",            "what?",              "dynamic", 2
   19, "komek",          "Көмек",          "help",               "static", 2
   20, "keshirim_surau", "Кешірім сұрау",  "to apologize",       "dynamic", 2
};

V = table([data{:,1}]', string(data(:,2)), string(data(:,3)), ...
          string(data(:,4)), string(data(:,5)), [data{:,6}]', ...
          'VariableNames', {'id','key','textKK','english','type','hands'});  % put the list into a table
end
