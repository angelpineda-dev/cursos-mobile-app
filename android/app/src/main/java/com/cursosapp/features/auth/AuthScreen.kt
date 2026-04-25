package com.cursosapp.features.auth

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

@Composable
fun AuthScreen(
    state: AuthUiState,
    scope: CoroutineScope,
    onSubmit: suspend (email: String, password: String, name: String, isLogin: Boolean) -> Unit,
) {
    var email by remember { mutableStateOf(state.email) }
    var password by remember { mutableStateOf(state.password) }
    var name by remember { mutableStateOf(state.name) }
    var isLogin by remember { mutableStateOf(state.isLogin) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text(
            text = if (isLogin) "Login" else "Sign Up",
            style = MaterialTheme.typography.headlineMedium,
        )

        if (!isLogin) {
            OutlinedTextField(
                value = name,
                onValueChange = { name = it },
                label = { Text("Name") },
            )
        }

        OutlinedTextField(
            value = email,
            onValueChange = { email = it },
            label = { Text("Email") },
        )

        OutlinedTextField(
            value = password,
            onValueChange = { password = it },
            label = { Text("Password") },
            visualTransformation = PasswordVisualTransformation(),
        )

        if (!state.errorMessage.isNullOrBlank()) {
            Text(state.errorMessage, color = MaterialTheme.colorScheme.error)
        }

        Button(
            onClick = {
                scope.launch { onSubmit(email, password, name, isLogin) }
            },
            enabled = email.isNotBlank() && password.length >= 8,
        ) {
            Text(if (isLogin) "Login" else "Create Account")
        }

        Button(onClick = { isLogin = !isLogin }) {
            Text(if (isLogin) "Need an account?" else "Already have an account?")
        }
    }
}
