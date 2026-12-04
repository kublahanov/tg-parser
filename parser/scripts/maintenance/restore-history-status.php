#!/usr/bin/env php
<?php

$directory = __DIR__ . '/../../var/history-audit';
$paths = glob($directory . '/*.jsonl');

if (!$paths) {
    echo "Результаты сверки не найдены.\n";
    exit(0);
}

foreach ($paths as $path) {
    $chatId = (int) basename($path, '.jsonl');
    $statePath = $directory . '/' . $chatId . '.recover.json';

    $state = is_file($statePath)
        ? json_decode(file_get_contents($statePath), true)
        : null;

    $completedLine = (int) ($state['line'] ?? 0);
    $total = 0;
    $processed = 0;
    $lineNumber = 0;
    $file = fopen($path, 'r');

    while (($line = fgets($file)) !== false) {
        $lineNumber++;
        $entry = json_decode($line, true);
        $count = count($entry['missing'] ?? []);
        $total += $count;

        if ($lineNumber <= $completedLine) {
            $processed += $count;
        }
    }

    fclose($file);
    $status = !$state ? 'не начато' : ($state['complete'] ? 'завершено' : 'в процессе');

    echo "Чат $chatId: $status" .
        ", обработано $processed/$total, добавлено " . (int) ($state['added'] ?? 0) .
        ', недоступно ' . count($state['unavailable'] ?? []) . ".\n";
}
