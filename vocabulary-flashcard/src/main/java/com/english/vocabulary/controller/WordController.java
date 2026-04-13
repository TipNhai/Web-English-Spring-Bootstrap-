package com.english.vocabulary.controller;

import com.english.vocabulary.entity.UserProgress;
import com.english.vocabulary.entity.Word;
import com.english.vocabulary.enums.PartOfSpeech;
import com.english.vocabulary.service.SpacedRepetitionService;
import com.english.vocabulary.service.WordService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api")
public class WordController {

    @Autowired
    private WordService wordService;

    @Autowired
    private SpacedRepetitionService spacedRepetitionService;

    @GetMapping("/words")
    public ResponseEntity<List<Map<String, Object>>> getAllWords() {
        return ResponseEntity.ok(convertToDtoList(wordService.getAllWords()));
    }

    @GetMapping("/words/search")
    public ResponseEntity<Object> searchWords(
            @RequestParam(required = false) Long topicId,
            @RequestParam(required = false) PartOfSpeech pos,
            @RequestParam(required = false) String query,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) Integer boxLevel,
            @RequestParam(required = false, defaultValue = "false") boolean shuffle,
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false, defaultValue = "21") int size
    ) {
        LocalDateTime start = null;
        LocalDateTime end = null;
        try {
            if (startDate != null && !startDate.isEmpty()) {
                start = LocalDateTime.parse(startDate + "T00:00:00");
            }
            if (endDate != null && !endDate.isEmpty()) {
                end = LocalDateTime.parse(endDate + "T23:59:59");
            }
        } catch (Exception e) {}

        // Handle Pageable
        Pageable pageable;
        if (page != null) {
            pageable = PageRequest.of(page, size, Sort.by("text").ascending());
        } else {
            pageable = Pageable.unpaged();
        }

        Page<Word> wordPage = wordService.searchWords(1L, topicId, pos, query, start, end, boxLevel, pageable);
        
        if (page != null) {
            // Return Paginated result
            Map<String, Object> result = new HashMap<>();
            result.put("content", convertToDtoList(wordPage.getContent()));
            result.put("totalPages", wordPage.getTotalPages());
            result.put("totalElements", wordPage.getTotalElements());
            result.put("currentPage", wordPage.getNumber());
            result.put("size", wordPage.getSize());
            return ResponseEntity.ok(result);
        } else {
            // Return full List (for practicing/shuffling)
            List<Word> searchResults = new ArrayList<>(wordPage.getContent());
            if (shuffle) {
                java.util.Collections.shuffle(searchResults);
            }
            return ResponseEntity.ok(convertToDtoList(searchResults));
        }
    }

    private List<Map<String, Object>> convertToDtoList(List<Word> words) {
        if (words == null) return new ArrayList<>();
        return words.stream().map(w -> {
            Map<String, Object> item = new HashMap<>();
            item.put("id", w.getId());
            item.put("text", w.getText() != null ? w.getText() : "");
            item.put("definition", w.getDefinition() != null ? w.getDefinition() : "");
            item.put("partOfSpeech", w.getPartOfSpeech() != null ? w.getPartOfSpeech().getDisplayName() : "");
            item.put("posKey", w.getPartOfSpeech() != null ? w.getPartOfSpeech().name() : "");
            item.put("createdAt", w.getCreatedAt() != null ? w.getCreatedAt().toString() : null);
            
            // Safe stream for topics
            List<Map<String, Object>> topics = (w.getTopics() != null)
                ? w.getTopics().stream().map(t -> {
                    Map<String, Object> tMap = new HashMap<>();
                    tMap.put("id", t.getId());
                    tMap.put("name", t.getName() != null ? t.getName() : "");
                    return tMap;
                }).collect(Collectors.toList())
                : new ArrayList<>();
            item.put("topics", topics);
            
            // Safe stream for examples
            List<Map<String, String>> examples = (w.getExamples() != null)
                ? w.getExamples().stream().map(ex -> {
                    Map<String, String> exMap = new HashMap<>();
                    exMap.put("sentence", ex.getSentence() != null ? ex.getSentence() : "");
                    exMap.put("translation", ex.getTranslation() != null ? ex.getTranslation() : "");
                    return exMap;
                }).collect(Collectors.toList())
                : new ArrayList<>();
            item.put("examples", examples);
            
            return item;
        }).collect(Collectors.toList());
    }

    @PostMapping("/words")
    public ResponseEntity<Map<String, Object>> addWord(@RequestBody Word word) {
        Map<String, Object> response = new HashMap<>();
        try {
            if (word.getText() == null || word.getText().trim().isEmpty()) {
                response.put("success", false);
                response.put("message", "Từ vựng không được để trống!");
                return ResponseEntity.badRequest().body(response);
            }
            Word saved = wordService.saveWord(word);
            response.put("success", true);
            response.put("message", "Thêm từ '" + saved.getText() + "' thành công!");
            response.put("data", convertToDtoList(java.util.Collections.singletonList(saved)).get(0));
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", "Lỗi: " + e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @GetMapping("/words/{id}")
    public ResponseEntity<Map<String, Object>> getWordById(@PathVariable Long id) {
        return wordService.getWordById(id)
                .map(w -> ResponseEntity.ok(convertToDtoList(java.util.Collections.singletonList(w)).get(0)))
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/words")
    public ResponseEntity<Map<String, Object>> deleteWords(@RequestParam List<Long> ids) {
        Map<String, Object> response = new HashMap<>();
        try {
            wordService.deleteWords(ids);
            response.put("success", true);
            response.put("message", "Đã xóa " + ids.size() + " từ vựng.");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @PostMapping("/words/bulk-topic")
    public ResponseEntity<Map<String, Object>> bulkAssignTopic(@RequestParam Long topicId, @RequestParam List<Long> wordIds) {
        Map<String, Object> response = new HashMap<>();
        try {
            wordService.assignTopicToWords(topicId, wordIds);
            response.put("success", true);
            response.put("message", "Đã gán chủ đề cho " + wordIds.size() + " từ vựng.");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @PostMapping("/review")
    public ResponseEntity<Map<String, Object>> processReview(@RequestBody Map<String, Object> body) {
        Map<String, Object> response = new HashMap<>();
        try {
            Long wordId = Long.valueOf(body.get("wordId").toString());
            boolean isRemembered = Boolean.parseBoolean(body.get("remembered").toString());
            UserProgress progress = spacedRepetitionService.processReview(1L, wordId, isRemembered);
            response.put("success", true);
            response.put("boxLevel", progress.getBoxLevel());
            response.put("nextReviewDate", progress.getNextReviewDate().toString());
            response.put("message", isRemembered
                    ? "✅ Tuyệt! Từ này được chuyển lên Box " + progress.getBoxLevel()
                    : "🔁 Tiếp tục ôn luyện! Từ này quay về Box 1");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("success", false);
            response.put("message", "Lỗi ghi nhận: " + e.getMessage());
            return ResponseEntity.internalServerError().body(response);
        }
    }

    @GetMapping("/words/pos-types")
    public ResponseEntity<List<Map<String, String>>> getPosTypes() {
        List<Map<String, String>> posTypes = new ArrayList<>();
        for (PartOfSpeech pos : PartOfSpeech.values()) {
            Map<String, String> map = new HashMap<>();
            map.put("key", pos.name());
            map.put("display", pos.getDisplayName());
            posTypes.add(map);
        }
        return ResponseEntity.ok(posTypes);
    }
}
