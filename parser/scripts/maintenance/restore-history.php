#!/usr/bin/env php
<?php

require_once __DIR__ . '/../../src/Collector.php';

function saveRecoveryState(string $path, array $state): void
{
    $temporaryPath = $path . '.tmp';
    $content = json_encode($state, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

    if (
        $content === false
        || file_put_contents($temporaryPath, $content) === false
        || !rename($temporaryPath, $path)
    ) {
        throw new RuntimeException("Не удалось записать прогресс восстановления: $path.");
    }
}

$options = getopt('', ['chat:', 'max-pages:']);
$maxPages = isset($options['max-pages']) ? max(1, (int) $options['max-pages']) : PHP_INT_MAX;

$db = [
    'host' => getenv('DB_HOST') ?: 'mysql',
    'port' => getenv('DB_PORT') ?: 3306,
    'dbname' => getenv('DB_NAME') ?: 'parser',
    'user' => getenv('DB_USER') ?: 'root',
    'password' => getenv('DB_PASSWORD') ?: '',
];

try {
    $collector = new Collector($db, getenv('API_URL') ?: 'http://api:9503/api');
    $directory = __DIR__ . '/../../var/history-audit';

    $paths = isset($options['chat'])
        ? [$directory . '/' . (int) $options['chat'] . '.jsonl']
        : glob($directory . '/*.jsonl');

    if (!$paths) {
        throw new RuntimeException('Файлы завершённой сверки не найдены.');
    }

    foreach ($paths as $path) {
        $chatId = (int) basename($path, '.jsonl');
        $audit = fopen($path, 'r');

        if ($audit === false) {
            throw new RuntimeException("Не удалось открыть результаты сверки: $path.");
        }

        $lastEntry = null;

        while (($line = fgets($audit)) !== false) {
            $lastEntry = json_decode($line, true);

            if (!str_ends_with($line, "\n") || !is_array($lastEntry)) {
                throw new RuntimeException("Повреждён файл сверки: $path.");
            }
        }

        if (!($lastEntry['complete'] ?? false)) {
            throw new RuntimeException("Сверка чата $chatId ещё не завершена.");
        }

        rewind($audit);
        $lock = fopen($directory . '/' . $chatId . '.recover.lock', 'c');

        if ($lock === false || !flock($lock, LOCK_EX | LOCK_NB)) {
            throw new RuntimeException("Восстановление чата $chatId уже выполняется.");
        }

        $statePath = $directory . '/' . $chatId . '.recover.json';

        $state = is_file($statePath)
            ? json_decode(file_get_contents($statePath), true)
            : null;

        if (!is_array($state)) {
            $state = ['line' => 0, 'added' => 0, 'unavailable' => [], 'complete' => false];
        }

        if ($state['complete']) {
            echo "Чат $chatId: восстановление уже завершено, добавлено {$state['added']}.\n";
            fclose($audit);
            fclose($lock);
            continue;
        }

        $lineNumber = 0;
        $processedPages = 0;

        while (($line = fgets($audit)) !== false) {
            $lineNumber++;

            if ($lineNumber <= $state['line']) {
                continue;
            }

            $entry = json_decode($line, true);
            $ids = $entry['missing'] ?? [];

            if (!$ids) {
                continue;
            }

            $minFreeGb = getenv('MEDIA_MIN_FREE_GB');
            $reserve = (is_numeric($minFreeGb) ? max(0, (float) $minFreeGb) : 20) * 1024 ** 3;
            $free = disk_free_space('/media');

            if ($free === false || $free < $reserve) {
                throw new RuntimeException('Недостаточно места для безопасного продолжения восстановления.');
            }

            $result = $collector->restoreMissingMessages($chatId, $ids);
            $state['line'] = $lineNumber;
            $state['added'] += $result['added'];
            $state['unavailable'] = array_merge($state['unavailable'], $result['unavailable']);
            saveRecoveryState($statePath, $state);
            $processedPages++;

            if ($processedPages % 10 === 0 || $result['unavailable']) {
                echo "Чат $chatId: страниц за запуск $processedPages, добавлено {$state['added']}, недоступно " .
                    count($state['unavailable']) . ".\n";
            }

            if ($processedPages >= $maxPages) {
                break;
            }

            usleep(500000);
        }

        if (feof($audit)) {
            $state['line'] = $lineNumber;
            $state['complete'] = true;
            saveRecoveryState($statePath, $state);
            echo "Чат $chatId: восстановление завершено, добавлено {$state['added']}, недоступно " .
                count($state['unavailable']) . ".\n";
        }

        fclose($audit);
        fclose($lock);
    }
} catch (Throwable $e) {
    fwrite(STDERR, "Ошибка восстановления: {$e->getMessage()}\n");
    exit(1);
}
