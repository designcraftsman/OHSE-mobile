package com.oshapp.backend.storage;

import io.minio.GetObjectArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.BucketExistsArgs;
import io.minio.MakeBucketArgs;
import io.minio.errors.MinioException;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.ByteArrayInputStream;
import java.io.IOException;

@Service
@RequiredArgsConstructor
@Slf4j
public class MinioStorageService implements ObjectStorageService {

    private final MinioClient minioClient;

    @Value("${app.minio.bucket:medical-docs}")
    private String bucket;

    @PostConstruct
    public void ensureBucket() {
        try {
            boolean exists = minioClient.bucketExists(BucketExistsArgs.builder().bucket(bucket).build());
            if (!exists) {
                minioClient.makeBucket(MakeBucketArgs.builder().bucket(bucket).build());
            }
        } catch (Exception e) {
            log.warn("Could not ensure MinIO bucket '{}': {}", bucket, e.getMessage());
        }
    }

    @Override
    public String putObject(String filename, String contentType, byte[] content) throws IOException {
        try {
            String objectName = System.currentTimeMillis() + "_" + filename;
            try (ByteArrayInputStream bais = new ByteArrayInputStream(content)) {
                minioClient.putObject(
                        PutObjectArgs.builder()
                                .bucket(bucket)
                                .object(objectName)
                                .contentType(contentType)
                                .stream(bais, content.length, -1)
                                .build()
                );
            }
            return objectName;
        } catch (MinioException e) {
            log.error("MinIO error", e);
            throw new IOException("Failed to upload to object storage", e);
        } catch (Exception e) {
            throw new IOException(e);
        }
    }

    @Override
    public byte[] getObject(String key) throws IOException {
        try {
            return minioClient.getObject(
                    GetObjectArgs.builder()
                            .bucket(bucket)
                            .object(key)
                            .build()
            ).readAllBytes();
        } catch (MinioException e) {
            log.error("MinIO error", e);
            throw new IOException("Failed to download from object storage", e);
        } catch (Exception e) {
            throw new IOException(e);
        }
    }
}
