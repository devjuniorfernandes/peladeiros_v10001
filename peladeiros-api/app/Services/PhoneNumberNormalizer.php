<?php

namespace App\Services;

use InvalidArgumentException;

class PhoneNumberNormalizer
{
    public function normalizeE164(string $rawPhone): string
    {
        $cleaned = preg_replace('/[^\d+]/', '', trim($rawPhone)) ?? '';

        if (str_starts_with($cleaned, '00')) {
            $cleaned = '+'.substr($cleaned, 2);
        }

        if (! str_starts_with($cleaned, '+')) {
            $digits = preg_replace('/\D/', '', $cleaned) ?? '';
            if (strlen($digits) === 9) {
                $cleaned = '+244'.$digits;
            } else {
                $cleaned = '+'.$digits;
            }
        }

        if (! preg_match('/^\+[1-9]\d{7,14}$/', $cleaned)) {
            throw new InvalidArgumentException('Número de telefone inválido para formato E.164.');
        }

        return $cleaned;
    }
}
