package com.example.library;

import com.example.library.service.LibraryService;
import com.example.library.web.ApiExceptionHandler;
import com.example.library.web.BookController;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@WebMvcTest(BookController.class)
@Import({LibraryService.class, ApiExceptionHandler.class})
class BookControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Test
    void listBooksReturnsJsonArray() throws Exception {
        mockMvc.perform(get("/api/books"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isArray());
    }

    @Test
    void addBookReturnsCreatedAvailableBook() throws Exception {
        mockMvc.perform(post("/api/books")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"title":"The Hobbit","author":"J. R. R. Tolkien"}
                                """))
                .andExpect(status().isCreated())
                .andExpect(header().string("Location", containsString("/api/books/")))
                .andExpect(jsonPath("$.id").isNumber())
                .andExpect(jsonPath("$.title").value("The Hobbit"))
                .andExpect(jsonPath("$.author").value("J. R. R. Tolkien"))
                .andExpect(jsonPath("$.available").value(true));
    }

    @Test
    void addBookRejectsBlankRequiredFields() throws Exception {
        mockMvc.perform(post("/api/books")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"title":" ","author":"Someone"}
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(containsString("title")));
    }

    @Test
    void checkoutAndReturnUpdateAvailability() throws Exception {
        MvcResult created = mockMvc.perform(post("/api/books")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"title":"Dune","author":"Frank Herbert"}
                                """))
                .andExpect(status().isCreated())
                .andReturn();
        JsonNode book = objectMapper.readTree(created.getResponse().getContentAsString());
        String id = book.get("id").asText();

        mockMvc.perform(post("/api/books/{id}/checkout", id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.available").value(false));

        mockMvc.perform(post("/api/books/{id}/return", id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.available").value(true));
    }

    @Test
    void checkoutOfUnavailableBookReturnsConflict() throws Exception {
        MvcResult created = mockMvc.perform(post("/api/books")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"title":"Foundation","author":"Isaac Asimov"}
                                """))
                .andExpect(status().isCreated())
                .andReturn();
        JsonNode book = objectMapper.readTree(created.getResponse().getContentAsString());
        String id = book.get("id").asText();

        mockMvc.perform(post("/api/books/{id}/checkout", id))
                .andExpect(status().isOk());

        mockMvc.perform(post("/api/books/{id}/checkout", id))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(containsString("already checked out")));
    }

    @Test
    void unknownBookReturnsNotFound() throws Exception {
        mockMvc.perform(get("/api/books/999999"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value(containsString("999999")));
    }
}
