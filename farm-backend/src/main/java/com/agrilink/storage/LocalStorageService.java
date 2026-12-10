package com.agrilink.storage;

import com.agrilink.common.error.ApiException;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;

@Service
public class LocalStorageService implements StorageService {
    private final Path root;

    public LocalStorageService(@Value("${agrilink.storage.local-root:./storage}") String root) {
        this.root = Paths.get(root).toAbsolutePath().normalize();
    }

    @Override
    public StoredObject store(
            String objectKey, String contentType, long size, InputStream content) {
        if (size <= 0 || size > 5_000_000)
            throw new ApiException(
                    HttpStatus.PAYLOAD_TOO_LARGE, "Image must be between 1 byte and 5 MB");
        if (contentType == null || !contentType.matches("image/(jpeg|png|webp)"))
            throw new ApiException(
                    HttpStatus.UNSUPPORTED_MEDIA_TYPE,
                    "Only JPEG, PNG or WebP images are supported");
        Path target = root.resolve(objectKey).normalize();
        if (!target.startsWith(root))
            throw new ApiException(HttpStatus.BAD_REQUEST, "Invalid storage key");
        try {
            Files.createDirectories(target.getParent());
            Files.copy(content, target, StandardCopyOption.REPLACE_EXISTING);
            return new StoredObject(objectKey, contentType, size);
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Image storage failed");
        }
    }

    @Override
    public void delete(String objectKey) {
        try {
            Files.deleteIfExists(root.resolve(objectKey).normalize());
        } catch (IOException ex) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Image deletion failed");
        }
    }
}
