package com.cursosapp.features.activities

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.cursosapp.core.models.CreateActivityRequest
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch
import java.time.Instant

@Composable
fun ActivitiesScreen(
    state: ActivitiesUiState,
    scope: CoroutineScope,
    onLoad: suspend () -> Unit,
    onCreate: suspend (CreateActivityRequest) -> Unit,
    onLogout: () -> Unit,
) {
    var title by remember { mutableStateOf("") }
    var minutes by remember { mutableStateOf("30") }
    var notes by remember { mutableStateOf("") }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text("Today", style = MaterialTheme.typography.headlineMedium)
            Button(onClick = onLogout) { Text("Logout") }
        }

        OutlinedTextField(value = title, onValueChange = { title = it }, label = { Text("Title") })
        OutlinedTextField(value = minutes, onValueChange = { minutes = it }, label = { Text("Minutes") })
        OutlinedTextField(value = notes, onValueChange = { notes = it }, label = { Text("Notes") })

        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Button(
                onClick = {
                    val min = minutes.toIntOrNull() ?: return@Button
                    val request = CreateActivityRequest(
                        title = title,
                        durationMin = min,
                        notes = notes.ifBlank { null },
                        date = Instant.now().toString(),
                        categoryId = null,
                    )
                    scope.launch { onCreate(request) }
                    title = ""
                    notes = ""
                },
                enabled = title.isNotBlank(),
            ) {
                Text("Save")
            }
            Button(onClick = { scope.launch { onLoad() } }) { Text("Refresh") }
        }

        if (!state.errorMessage.isNullOrBlank()) {
            Text(state.errorMessage, color = MaterialTheme.colorScheme.error)
        }

        LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            items(state.items) { item ->
                Card(modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(item.title, style = MaterialTheme.typography.titleMedium)
                        Text("${item.durationMin} min", style = MaterialTheme.typography.bodyMedium)
                        if (!item.notes.isNullOrBlank()) {
                            Text(item.notes, style = MaterialTheme.typography.bodySmall)
                        }
                    }
                }
            }
        }
    }
}
