package com.english.vocabulary.controller;

import com.english.vocabulary.entity.Word;
import com.english.vocabulary.enums.PartOfSpeech;
import com.english.vocabulary.service.TopicService;
import com.english.vocabulary.service.WordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class FlashcardController {

    @Autowired
    private WordService wordService;

    @Autowired
    private TopicService topicService;

    @GetMapping("/")
    public String index(Model model) {
        model.addAttribute("words", wordService.getAllWords());
        model.addAttribute("topics", topicService.getAllTopics());
        model.addAttribute("posTypes", PartOfSpeech.values());
        model.addAttribute("word", new Word());
        model.addAttribute("searchWord", new Word()); // For search filter if needed
        return "web/home";
    }

    @GetMapping("/flashcards")
    public String flashcards(Model model) {
        model.addAttribute("words", wordService.getAllWords());
        model.addAttribute("topics", topicService.getAllTopics());
        model.addAttribute("posTypes", PartOfSpeech.values());
        return "web/flashcards";
    }
}
