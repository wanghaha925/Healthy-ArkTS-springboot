package com.healthy.server.controller;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;
import com.healthy.server.entity.UserDeviceEntity;
import com.healthy.server.service.UserDeviceService;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user-devices")
public class UserDeviceController {
    private final UserDeviceService userDeviceService;

    public UserDeviceController(UserDeviceService userDeviceService) {
        this.userDeviceService = userDeviceService;
    }

    @GetMapping("/user/{userId}")
    public List<UserDeviceEntity> findByUserId(@PathVariable Integer userId) {
        return userDeviceService.findByUserId(userId);
    }

    @GetMapping("/{id}")
    public ResponseEntity<UserDeviceEntity> findById(@PathVariable Integer id) {
        UserDeviceEntity device = userDeviceService.findById(id);
        if (device == null) {
            return ResponseEntity.notFound().build();
        }
        device.setPay_token(null);
        return ResponseEntity.ok(device);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public UserDeviceEntity create(@RequestBody UserDeviceEntity device) {
        UserDeviceEntity saved = userDeviceService.create(device);
        saved.setPay_token(null);
        return saved;
    }

    @PutMapping("/{id}/pay")
    public UserDeviceEntity confirmPay(@PathVariable Integer id, @RequestBody Map<String, String> req) {
        UserDeviceEntity device = userDeviceService.confirmPay(id, req.get("payMethod"));
        if (device != null) {
            device.setPay_token(null);
        }
        return device;
    }

    @GetMapping(value = "/{id}/qrcode", produces = MediaType.IMAGE_PNG_VALUE)
    public ResponseEntity<byte[]> qrcode(@PathVariable Integer id, HttpServletRequest request) throws Exception {
        UserDeviceEntity device = userDeviceService.findById(id);
        if (device == null || device.getPay_token() == null) {
            return ResponseEntity.notFound().build();
        }
        String base = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort();
        String url = base + "/api/user-devices/pay-confirm?id=" + id + "&token=" + device.getPay_token();
        byte[] png = encodeQrPng(url, 300);
        return ResponseEntity.ok()
                .contentType(MediaType.IMAGE_PNG)
                .header("Cache-Control", "no-store")
                .body(png);
    }

    @GetMapping(value = "/pay-confirm", produces = MediaType.TEXT_HTML_VALUE + ";charset=UTF-8")
    public ResponseEntity<String> payConfirm(@RequestParam Integer id,
                                             @RequestParam String token,
                                             @RequestParam(required = false, defaultValue = "wechat") String payMethod) {
        UserDeviceService.PayResult result = userDeviceService.confirmPayWithToken(id, token, payMethod);
        String body = switch (result) {
            case SUCCESS -> resultPage("✅", "支付成功", "请回到 App 查看订单", "#4CAF50");
            case ALREADY_PAID -> resultPage("✅", "订单已支付", "无需重复操作", "#4CAF50");
            case NOT_FOUND -> resultPage("❌", "订单不存在", "请确认二维码是否正确", "#e53935");
            case INVALID_TOKEN -> resultPage("❌", "二维码已失效或被篡改", "请回到 App 重新生成", "#e53935");
        };
        return ResponseEntity.ok()
                .contentType(MediaType.valueOf(MediaType.TEXT_HTML_VALUE + ";charset=UTF-8"))
                .body(body);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer id) {
        userDeviceService.delete(id);
    }

    private static byte[] encodeQrPng(String content, int size) throws Exception {
        Map<EncodeHintType, Object> hints = new EnumMap<>(EncodeHintType.class);
        hints.put(EncodeHintType.CHARACTER_SET, StandardCharsets.UTF_8.name());
        hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.M);
        hints.put(EncodeHintType.MARGIN, 1);
        BitMatrix matrix = new QRCodeWriter().encode(content, BarcodeFormat.QR_CODE, size, size, hints);
        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            MatrixToImageWriter.writeToStream(matrix, "PNG", out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
    }

    private static String resultPage(String icon, String title, String subtitle, String color) {
        return "<!doctype html><html lang=\"zh\"><head><meta charset=\"utf-8\"/>"
                + "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"/>"
                + "<title>" + title + "</title>"
                + "<style>body{margin:0;font-family:-apple-system,BlinkMacSystemFont,'Helvetica Neue',Arial,sans-serif;"
                + "background:#f5f5f5;display:flex;align-items:center;justify-content:center;min-height:100vh}"
                + ".card{background:#fff;border-radius:16px;padding:40px 32px;text-align:center;"
                + "box-shadow:0 8px 24px rgba(0,0,0,.08);max-width:320px;width:80%}"
                + ".icon{font-size:64px;line-height:1;margin-bottom:16px}"
                + ".title{font-size:22px;font-weight:600;color:" + color + ";margin:0 0 8px}"
                + ".sub{font-size:14px;color:#666;margin:0}</style></head>"
                + "<body><div class=\"card\"><div class=\"icon\">" + icon + "</div>"
                + "<p class=\"title\">" + title + "</p><p class=\"sub\">" + subtitle + "</p></div></body></html>";
    }
}
