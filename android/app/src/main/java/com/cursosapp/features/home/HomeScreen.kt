package com.cursosapp.features.home

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun HomeScreen(
    onOpenHistory: () -> Unit,
    onOpenGoals: () -> Unit,
    onOpenReminders: () -> Unit,
    onOpenReports: () -> Unit,
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text(
            text = "CursosApp",
            style = MaterialTheme.typography.headlineMedium,
        )
        Button(onClick = onOpenHistory) { Text("History") }
        Button(onClick = onOpenGoals) { Text("Goals") }
        Button(onClick = onOpenReminders) { Text("Reminders") }
        Button(onClick = onOpenReports) { Text("Reports") }
    }
}
