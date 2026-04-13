package com.english.vocabulary.service;

import com.english.vocabulary.entity.Topic;
import com.english.vocabulary.entity.Word;
import com.english.vocabulary.repository.TopicRepository;
import com.english.vocabulary.repository.WordRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class TopicService {

    @Autowired
    private TopicRepository topicRepository;

    @Autowired
    private WordRepository wordRepository;

    public List<Topic> getAllTopics() {
        return topicRepository.findAll();
    }

    public Topic saveTopic(Topic topic) {
        return topicRepository.save(topic);
    }

    public void addWordToTopic(Long wordId, Long topicId) {
        Optional<Word> wordOpt = wordRepository.findById(wordId);
        Optional<Topic> topicOpt = topicRepository.findById(topicId);

        if (wordOpt.isPresent() && topicOpt.isPresent()) {
            Word word = wordOpt.get();
            Topic topic = topicOpt.get();
            word.getTopics().add(topic);
            topic.getWords().add(word);
            wordRepository.save(word);
        }
    }

    public Topic updateTopic(Long id, Topic topicDetails) {
        Topic topic = topicRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Topic not found"));
        topic.setName(topicDetails.getName());
        topic.setDescription(topicDetails.getDescription());
        return topicRepository.save(topic);
    }

    public void deleteTopic(Long id) {
        System.out.println("Deleting topic with ID: " + id);
        Topic topic = topicRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Topic not found"));
        
        // Chỉ cho phép xóa nếu không có từ vựng nào thuộc chủ đề này
        if (topic.getWords() != null && !topic.getWords().isEmpty()) {
            System.out.println("Deletion failed: Topic " + id + " contains " + topic.getWords().size() + " words.");
            throw new RuntimeException("Không thể xóa chủ đề vì vẫn còn " + topic.getWords().size() + " từ vựng thuộc chủ đề này.");
        }
        
        topicRepository.delete(topic);
        System.out.println("Topic deletion completed for ID: " + id);
    }
}
