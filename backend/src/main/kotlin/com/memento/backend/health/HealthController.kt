package com.memento.backend.health

import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.RestController

/** 서버가 요청을 받을 수 있는지 확인하는 엔드포인트. 개발 환경 확인과 배포 상태 점검에 쓴다. */
@RestController
class HealthController {
    @GetMapping("/health")
    fun health(): HealthResponse = HealthResponse(status = "ok")
}

data class HealthResponse(val status: String)
