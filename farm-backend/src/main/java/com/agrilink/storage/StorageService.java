package com.agrilink.storage;

import java.io.InputStream;

public interface StorageService {
    StoredObject store(String objectKey, String contentType, long size, InputStream content);

    void delete(String objectKey);

    record StoredObject(String objectKey, String contentType, long size) {}
}
