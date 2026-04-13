package com.english.vocabulary.service;

import com.english.vocabulary.entity.UserProgress;
import com.english.vocabulary.entity.Word;
import com.english.vocabulary.repository.UserProgressRepository;
import com.english.vocabulary.repository.WordRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@Transactional
public class SpacedRepetitionService {

    @Autowired
    private UserProgressRepository progressRepository;

    @Autowired
    private WordRepository wordRepository;

    // Các level box và số ngày tương ứng để ôn lại
    // Box 1: 1 day, Box 2: 3 days, Box 3: 7 days, Box 4: 14 days, Box 5: 30 days
    private int getIntervalForBox(int boxLevel) {
        switch (boxLevel) {
            case 1: return 1;
            case 2: return 3;
            case 3: return 7;
            case 4: return 14;
            case 5: return 30;
            default: return 60; // Thêm mức dài hạn
        }
    }

    public List<UserProgress> getWordsToReviewToday(Long userId) {
        return progressRepository.findDueReviews(userId, LocalDate.now());
    }

    public UserProgress processReview(Long userId, Long wordId, boolean isRemembered) {
        UserProgress progress = progressRepository.findByUserIdAndWordId(userId, wordId);

        if (progress == null) {
            // Lần đầu ôn
            progress = new UserProgress();
            progress.setUserId(userId);
            Word word = wordRepository.findById(wordId).orElseThrow(() -> new RuntimeException("Word not found"));
            progress.setWord(word);
        }

        int currentBox = progress.getBoxLevel() != null ? progress.getBoxLevel() : 1;

        if (isRemembered) {
            currentBox++; // Thuộc bài -> chuyển lên box cao hơn
        } else {
            currentBox = 1; // Quên -> quay về box 1
        }

        progress.setBoxLevel(currentBox);
        progress.setNextReviewDate(LocalDate.now().plusDays(getIntervalForBox(currentBox)));

        return progressRepository.save(progress);
    }
}
