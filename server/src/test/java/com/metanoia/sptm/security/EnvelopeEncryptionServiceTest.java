package com.metanoia.sptm.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.metanoia.sptm.config.SptmProperties;
import java.util.Base64;
import java.util.HexFormat;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class EnvelopeEncryptionServiceTest {

    private static final String AAD = "owner:task:title";

    private final EnvelopeEncryptionService service = serviceWithMasterKey(1);
    private final byte[] dataKey = service.generateWrappedDataKey();

    private static EnvelopeEncryptionService serviceWithMasterKey(int firstByte) {
        byte[] key = new byte[32];
        key[0] = (byte) firstByte;
        return new EnvelopeEncryptionService(provider(Base64.getEncoder().encodeToString(key)));
    }

    private static DevLocalKeyProvider provider(String masterKeyBase64) {
        return new DevLocalKeyProvider(
                new SptmProperties(null, new SptmProperties.Encryption(masterKeyBase64), null));
    }

    @ParameterizedTest
    @ValueSource(strings = {"Call the bank", "", "Çalışma görüşmesi 📅\nline two"})
    void decryptsWhatItEncrypted(String plaintext) {
        String ciphertext = service.encryptText(plaintext, dataKey, AAD);

        assertThat(ciphertext).isNotEmpty().isNotEqualTo(plaintext);
        assertThat(service.decryptText(ciphertext, dataKey, AAD)).isEqualTo(plaintext);
    }

    @Test
    void equalTextsHaveDifferentCiphertexts() {
        assertThat(service.encryptText("Same", dataKey, AAD))
                .isNotEqualTo(service.encryptText("Same", dataKey, AAD));
    }

    @Test
    void everyModifiedByteIsDetected() {
        byte[] encrypted = Base64.getDecoder().decode(service.encryptText("Secret", dataKey, AAD));
        for (int i = 0; i < encrypted.length; i++) {
            byte[] modified = encrypted.clone();
            modified[i] ^= 1;
            assertNotDecrypted(service, Base64.getEncoder().encodeToString(modified), dataKey, AAD);
        }
    }

    @ParameterizedTest
    @ValueSource(strings = {"", "AAAA", "not Base64!"})
    void malformedCiphertextIsRejected(String ciphertext) {
        assertNotDecrypted(service, ciphertext, dataKey, AAD);
    }

    @Test
    void ciphertextIsBoundToItsPlace() {
        String ciphertext = service.encryptText("Secret", dataKey, AAD);

        assertNotDecrypted(service, ciphertext, dataKey, "owner:task:description");
        assertNotDecrypted(service, ciphertext, dataKey, "other:task:title");
    }

    @Test
    void otherKeysCannotDecrypt() {
        String ciphertext = service.encryptText("Secret", dataKey, AAD);

        assertNotDecrypted(service, ciphertext, service.generateWrappedDataKey(), AAD);
        assertNotDecrypted(serviceWithMasterKey(2), ciphertext, dataKey, AAD);
    }

    @Test
    void nullStaysNull() {
        assertThat(service.encryptNullable(null, dataKey, AAD)).isNull();
        assertThat(service.decryptNullable(null, dataKey, AAD)).isNull();
        String ciphertext = service.encryptNullable("Home", dataKey, AAD);
        assertThat(service.decryptNullable(ciphertext, dataKey, AAD)).isEqualTo("Home");
    }

    @Test
    void dataKeysAre256BitsLongAndWrapped() {
        DevLocalKeyProvider provider = provider(Base64.getEncoder().encodeToString(new byte[32]));
        byte[] wrapped = new EnvelopeEncryptionService(provider).generateWrappedDataKey();
        byte[] key = provider.unwrapDataKey(wrapped);

        assertThat(key).hasSize(32);
        assertThat(HexFormat.of().formatHex(wrapped)).doesNotContain(HexFormat.of().formatHex(key));
        assertThat(provider.wrapDataKey(key)).isNotEqualTo(wrapped);
    }

    @ParameterizedTest
    @ValueSource(ints = {0, 16, 31, 33})
    void masterKeysOfOtherLengthsAreRejected(int length) {
        assertThatIllegalArgumentException()
                .isThrownBy(() -> provider(Base64.getEncoder().encodeToString(new byte[length])))
                .withMessageContaining("32 bytes");
    }

    @Test
    void invalidMasterKeysAreRejectedWithoutRepeatingThem() {
        assertThatIllegalArgumentException()
                .isThrownBy(() -> provider("my secret!"))
                .withMessageContaining("Base64")
                .withMessageNotContaining("my secret!");
        assertThatIllegalArgumentException().isThrownBy(() -> provider(null));
    }

    private static void assertNotDecrypted(
            EnvelopeEncryptionService service, String ciphertext, byte[] dataKey, String aad) {
        assertThatThrownBy(() -> service.decryptText(ciphertext, dataKey, aad))
                .isInstanceOf(EncryptionException.class);
    }
}
