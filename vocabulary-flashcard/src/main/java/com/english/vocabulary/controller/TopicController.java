package com.english.vocabulary.controller;

import com.english.vocabulary.entity.Topic;
import com.english.vocabulary.service.TopicService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/topics")
public class TopicController {

    @Autowired
    private TopicService topicService;

    @GetMapping
    public ResponseEntity<List<Topic>> getAllTopics() {
        return ResponseEntity.ok(topicService.getAllTopics());
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> addTopic(@RequestBody Topic topic) {
        Map<String, Object> response = new HashMap<>();
        try {
            Topic saved = topicService.saveTopic(topic);
            response.put("success", true);
            response.put("data", saved);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<Map<String, Object>> updateTopic(@PathVariable Long id, @RequestBody Topic topic) {
        Map<String, Object> response = new HashMap<>();
        try {
            Topic updated = topicService.updateTopic(id, topic);
            response.put("success", true);
            response.put("data", updated);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, Object>> deleteTopic(@PathVariable Long id) {
        Map<String, Object> response = new HashMap<>();
        try {
            topicService.deleteTopic(id);
            response.put("success", true);
            response.put("message", "Topic deleted successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }
}
