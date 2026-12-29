package com.example.library.web;

import com.example.library.model.Book;
import com.example.library.model.CreateBookRequest;
import com.example.library.service.LibraryService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

import java.net.URI;
import java.util.List;

@RestController
@RequestMapping("/api/books")
public class BookController {

    private final LibraryService libraryService;

    public BookController(LibraryService libraryService) {
        this.libraryService = libraryService;
    }

    @GetMapping
    public List<Book> findAll() {
        return libraryService.findAll();
    }

    @GetMapping("/{id}")
    public Book findById(@PathVariable long id) {
        return libraryService.findById(id);
    }

    @PostMapping
    public ResponseEntity<Book> add(@Valid @RequestBody CreateBookRequest request) {
        Book created = libraryService.add(request);
        URI location = ServletUriComponentsBuilder.fromCurrentRequest()
                .path("/{id}")
                .buildAndExpand(created.id())
                .toUri();
        return ResponseEntity.created(location).body(created);
    }

    @PostMapping("/{id}/checkout")
    public Book checkout(@PathVariable long id) {
        return libraryService.checkout(id);
    }

    @PostMapping("/{id}/return")
    public Book returnBook(@PathVariable long id) {
        return libraryService.returnBook(id);
    }
}
