package com.english.vocabulary.repository;

import com.english.vocabulary.entity.Word;
import com.english.vocabulary.enums.PartOfSpeech;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface WordRepository extends JpaRepository<Word, Long> {

    @EntityGraph(attributePaths = {"topics"})
    @Query("SELECT w FROM Word w JOIN w.topics t WHERE t.id = :topicId")
    List<Word> findWordsByTopicId(@Param("topicId") Long topicId);

    @EntityGraph(attributePaths = {"examples"})
    @Query("SELECT w FROM Word w")
    List<Word> findAllWordsWithExamples();

    @EntityGraph(attributePaths = {"topics"})
    @Query("SELECT DISTINCT w FROM Word w " +
           "LEFT JOIN w.topics t " +
           "LEFT JOIN w.userProgressList up " +
           "WHERE (:userId IS NULL OR up.userId = :userId OR up.userId IS NULL) " +
           "AND (:topicId IS NULL OR t.id = :topicId) " +
           "AND (:pos IS NULL OR w.partOfSpeech = :pos) " +
           "AND (:searchTerm IS NULL OR (LOWER(w.text) LIKE LOWER(CONCAT('%', :searchTerm, '%')) OR LOWER(w.definition) LIKE LOWER(CONCAT('%', :searchTerm, '%')))) " +
           "AND (:startDate IS NULL OR w.createdAt >= :startDate) " +
           "AND (:endDate IS NULL OR w.createdAt <= :endDate) " +
           "AND (:boxLevel IS NULL OR up.boxLevel = :boxLevel)")
    Page<Word> findWordsByFilters(
            @Param("userId") Long userId,
            @Param("topicId") Long topicId,
            @Param("pos") PartOfSpeech pos,
            @Param("searchTerm") String searchTerm,
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate,
            @Param("boxLevel") Integer boxLevel,
            Pageable pageable
    );
}
