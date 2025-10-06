package com.oshapp.backend.storage;

import java.io.IOException;

public interface ObjectStorageService {
    String putObject(String filename, String contentType, byte[] content) throws IOException;
    byte[] getObject(String key) throws IOException;
}
