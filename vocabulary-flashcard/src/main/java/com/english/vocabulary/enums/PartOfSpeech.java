package com.english.vocabulary.enums;

public enum PartOfSpeech {
    NOUN("Danh từ (Noun)"),
    VERB("Động từ (Verb)"),
    ADJECTIVE("Tính từ (Adjective)"),
    ADVERB("Trạng từ (Adverb)"),
    PREPOSITION("Giới từ (Preposition)"),
    CONJUNCTION("Liên từ (Conjunction)"),
    INTERJECTION("Thán từ (Interjection)"),
    PRONOUN("Đại từ (Pronoun)"),
    DETERMINER("Từ hạn định (Determiner)"),
    PHRASE("Cụm từ (Phrase)"),
    IDIOM("Thành ngữ (Idiom)");

    private final String displayName;

    PartOfSpeech(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }
}
