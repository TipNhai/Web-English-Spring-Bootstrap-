package com.english.vocabulary.service;

import com.english.vocabulary.entity.Word;
import com.english.vocabulary.entity.WordRelation;
import com.english.vocabulary.enums.RelationType;
import com.english.vocabulary.repository.WordRelationRepository;
import com.english.vocabulary.repository.WordRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class WordRelationService {

    @Autowired
    private WordRelationRepository relationRepository;

    @Autowired
    private WordRepository wordRepository;

    public List<Word> getRelatedWords(Long wordId, RelationType type) {
        return relationRepository.findRelatedWords(wordId, type);
    }

    public WordRelation createRelation(Long wordId1, Long wordId2, RelationType type) {
        Optional<Word> w1 = wordRepository.findById(wordId1);
        Optional<Word> w2 = wordRepository.findById(wordId2);

        if (w1.isPresent() && w2.isPresent()) {
            WordRelation wr = new WordRelation();
            wr.setWord1(w1.get());
            wr.setWord2(w2.get());
            wr.setRelationType(type);
            return relationRepository.save(wr);
        }
        throw new IllegalArgumentException("One or both words not found");
    }
}
