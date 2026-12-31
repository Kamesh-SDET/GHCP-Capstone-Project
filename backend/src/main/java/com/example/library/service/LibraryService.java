package com.example.library.service;

import com.example.library.model.Book;
import com.example.library.model.CreateBookRequest;
import org.springframework.stereotype.Service;

import java.util.Comparator;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class LibraryService {

    private final AtomicLong idSequence = new AtomicLong();
    private final ConcurrentMap<Long, Book> books = new ConcurrentHashMap<>();

    public List<Book> findAll() {
        return books.values().stream()
                .sorted(Comparator.comparingLong(Book::id))
                .toList();
    }

    public List<Book> findByAvailability(boolean available) {
        return findAll().stream()
                .filter(book -> book.available() == available)
                .toList();
    }

    public Book findById(long id) {
        Book book = books.get(id);
        if (book == null) {
            throw new BookNotFoundException(id);
        }
        return book;
    }

    public Book add(CreateBookRequest request) {
        long id = idSequence.incrementAndGet();
        Book book = new Book(id, request.title().trim(), request.author().trim(), true);
        books.put(id, book);
        return book;
    }

    public Book checkout(long id) {
        return changeAvailability(id, true, false, "is already checked out");
    }

    public Book returnBook(long id) {
        return changeAvailability(id, false, true, "is already available");
    }

    private Book changeAvailability(long id, boolean expected, boolean updated, String conflictReason) {
        return books.compute(id, (key, current) -> {
            if (current == null) {
                throw new BookNotFoundException(id);
            }
            if (current.available() != expected) {
                throw new BookConflictException(id, conflictReason);
            }
            return new Book(current.id(), current.title(), current.author(), updated);
        });
    }
}
