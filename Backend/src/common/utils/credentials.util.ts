import { randomInt } from 'crypto';

/**
 * Generates a username from the customer's name + date of birth.
 * Two possible formats (randomly chosen each attempt):
 *   1. firstname + year        → deven2004
 *   2. firstname + ddmm        → deven0109  (day=01, month=09)
 */
export function generateUsername(fullName: string, dateOfBirth?: Date | string): string {
  const base = fullName
    .toLowerCase()
    .trim()
    .split(' ')[0]
    .replace(/[^a-z]/g, '');

  if (dateOfBirth) {
    const dob = new Date(dateOfBirth);
    const year = dob.getFullYear().toString();                             // e.g. 2004
    const day  = dob.getDate().toString().padStart(2, '0');               // e.g. 01
    const month = (dob.getMonth() + 1).toString().padStart(2, '0');       // e.g. 09
    const ddmm = `${day}${month}`;

    // Randomly pick one of the two formats
    const useYear = Math.random() < 0.5;
    return `${base}${useYear ? year : ddmm}`;
  }

  // Fallback: name + random 4-digit number if no DOB provided
  const fallback = Math.floor(1000 + Math.random() * 9000);
  return `${base}${fallback}`;
}

/**
 * Password is set to the customer's phone number.
 */
export function generatePassword(phoneNumber: string): string {
  return phoneNumber;
}