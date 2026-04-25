package com.cursosapp.features.auth

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.cursosapp.core.models.AuthResponse
import com.cursosapp.core.network.ApiClient

data class AuthUiState(
    val email: String = "",
    val password: String = "",
    val name: String = "",
    val isLogin: Boolean = true,
    val isLoading: Boolean = false,
    val errorMessage: String? = null,
    val session: AuthResponse? = null,
)

class AuthViewModel(private val apiClient: ApiClient) {
    var state by mutableStateOf(AuthUiState())
        private set

    fun updateForm(email: String, password: String, name: String, isLogin: Boolean) {
        state = state.copy(
            email = email,
            password = password,
            name = name,
            isLogin = isLogin,
        )
    }

    suspend fun submit() {
        state = state.copy(isLoading = true, errorMessage = null)
        state = try {
            val response = if (state.isLogin) {
                apiClient.login(state.email, state.password)
            } else {
                apiClient.signup(state.email, state.password, state.name)
            }
            state.copy(isLoading = false, session = response)
        } catch (error: Exception) {
            state.copy(isLoading = false, errorMessage = error.message ?: "Request failed")
        }
    }
}
