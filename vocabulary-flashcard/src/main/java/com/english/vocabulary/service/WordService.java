package com.english.vocabulary.service;

import com.english.vocabulary.entity.Word;
import com.english.vocabulary.enums.PartOfSpeech;
import com.english.vocabulary.repository.TopicRepository;
import com.english.vocabulary.repository.WordRelationRepository;
import com.english.vocabulary.repository.WordRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class WordService {

    @Autowired
    private WordRepository wordRepository;

    @Autowired
    private TopicRepository topicRepository;

    @Autowired
    private WordRelationRepository relationRepository;

    public List<Word> getAllWords() {
        return wordRepository.findAllWordsWithExamples();
    }

    public List<Word> getWordsByTopic(Long topicId) {
        return wordRepository.findWordsByTopicId(topicId);
    }

    public Optional<Word> getWordById(Long id) {
        Optional<Word> word = wordRepository.findById(id);
        word.ifPresent(w -> {
            // Kích hoạt load dữ liệu Lazy trong Transaction
            if (w.getTopics() != null) w.getTopics().size();
            if (w.getExamples() != null) w.getExamples().size();
        });
        return word;
    }

    public Word saveWord(Word word) {
        if (word.getId() != null) {
            // Cập nhật từ vựng hiện có
            Word existing = wordRepository.findById(word.getId()).orElse(null);
            if (existing != null) {
                existing.setText(word.getText());
                existing.setDefinition(word.getDefinition());
                existing.setPartOfSpeech(word.getPartOfSpeech());
                
                // Cập nhật danh mục (Topics)
                if (word.getTopics() != null) {
                    existing.setTopics(word.getTopics());
                }
                
                // Cập nhật ví dụ (Examples) - Xóa cũ thêm mới nhờ orphanRemoval = true
                if (word.getExamples() != null) {
                    existing.getExamples().clear();
                    for (com.english.vocabulary.entity.Example ex : word.getExamples()) {
                        ex.setWord(existing);
                        existing.getExamples().add(ex);
                    }
                }
                
                return wordRepository.save(existing);
            }
        }
        
        // Lưu mới
        if (word.getExamples() != null) {
            word.getExamples().forEach(ex -> ex.setWord(word));
        }
        return wordRepository.save(word);
    }

    @Transactional
    public void assignTopicToWords(Long topicId, List<Long> wordIds) {
        com.english.vocabulary.entity.Topic topic = topicRepository.findById(topicId).orElse(null);
        if (topic == null || wordIds == null || wordIds.isEmpty()) return;

        List<Word> words = wordRepository.findAllById(wordIds);
        for (Word word : words) {
            word.getTopics().add(topic);
        }
        wordRepository.saveAll(words);
    }

    public void deleteWord(Long id) {
        System.out.println("Cleaning relations for word ID: " + id);
        relationRepository.deleteByWordId(id);
        
        System.out.println("Deleting word with ID: " + id);
        wordRepository.deleteById(id);
        System.out.println("Word deletion completed for ID: " + id);
    }

    @Transactional
    public void deleteWords(List<Long> ids) {
        if (ids == null || ids.isEmpty()) return;
        System.out.println("Bulk deleting words: " + ids);
        for (Long id : ids) {
            deleteWord(id);
        }
    }

    public Page<Word> searchWords(Long userId, Long topicId, PartOfSpeech pos, String searchTerm, 
                                 LocalDateTime startDate, LocalDateTime endDate, Integer boxLevel, Pageable pageable) {
        Page<Word> words = wordRepository.findWordsByFilters(userId, topicId, pos, searchTerm, startDate, endDate, boxLevel, pageable);
        // Khởi tạo lazy collections tránh lỗi OCIV
        words.forEach(w -> {
            if (w.getTopics() != null) w.getTopics().size();
            if (w.getExamples() != null) w.getExamples().size();
        });
        return words;
    }
}
