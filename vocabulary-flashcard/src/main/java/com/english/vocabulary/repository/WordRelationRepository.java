package com.english.vocabulary.repository;

import com.english.vocabulary.entity.Word;
import com.english.vocabulary.entity.WordRelation;
import com.english.vocabulary.enums.RelationType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface WordRelationRepository extends JpaRepository<WordRelation, Long> {

    @Modifying
    @Query("DELETE FROM WordRelation wr WHERE wr.word1.id = :wordId OR wr.word2.id = :wordId")
    void deleteByWordId(@Param("wordId") Long wordId);

    // JPQL hai chiều: Nếu word1 = wordId thì trả về word2, ngược lại trả về word1
    @Query("SELECT CASE WHEN wr.word1.id = :wordId THEN wr.word2 ELSE wr.word1 END " +
           "FROM WordRelation wr " +
           "WHERE (wr.word1.id = :wordId OR wr.word2.id = :wordId) " +
           "AND wr.relationType = :relType")
    List<Word> findRelatedWords(@Param("wordId") Long wordId, @Param("relType") RelationType relType);
}
