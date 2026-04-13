package com.english.vocabulary.repository;

import com.english.vocabulary.entity.UserProgress;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface UserProgressRepository extends JpaRepository<UserProgress, Long> {

    // Lấy những từ cần ôn tập ngay hôm nay (next_review_date <= currentDate)
    @Query("SELECT up FROM UserProgress up JOIN FETCH up.word w WHERE up.userId = :userId AND up.nextReviewDate <= :currentDate")
    List<UserProgress> findDueReviews(@Param("userId") Long userId, @Param("currentDate") LocalDate currentDate);

    UserProgress findByUserIdAndWordId(Long userId, Long wordId);
}
