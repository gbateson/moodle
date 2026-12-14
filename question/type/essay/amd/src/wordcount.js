// This file is part of Moodle - http://moodle.org/
//
// Moodle is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Moodle is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Moodle.  If not, see <http://www.gnu.org/licenses/>.

/**
 * Live word count, and word limit warning, for responses to essay questions.
 *
 * @module     qtype_essay/wordcount
 * @copyright  2026 Amanda Doughty <m.doughty@ucl.ac.uk>
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

import {getString} from 'core/str';

const SELECTORS = {
    WORD_COUNT: '[data-region="wordcount"]',
    WORD_LIMIT_MESSAGE: '[data-region="wordlimitmessage"]',
    WORD_LIMIT_BOX: '.qtype_essay_wordlimitbox',
};

/** How often to look for the editor instance, in milliseconds. */
const EDITOR_POLL_INTERVAL = 500;

/** How many times to look for the editor instance before giving up. */
const EDITOR_POLL_ATTEMPTS = 20;

/**
 * Count the words in some text, in the same way as count_words() in lib/moodlelib.php,
 * so that the live count matches the count used to validate the response.
 *
 * @param {String} text The text, which may contain HTML.
 * @returns {Number} The number of words.
 */
export const countWords = (text) => {
    if (typeof text !== 'string' || text === '') {
        return 0;
    }
    // Add a space after close tags that are not obviously inline, and after <br>, as they separate words.
    text = text.replace(/(<\/(?!(?:a|b|del|em|i|ins|s|small|span|strong|sub|sup|u)>)\w+>|<br>|<br\s*\/>)/g, '$1 ');
    // Remove the HTML tags and decode HTML entities.
    text = new DOMParser().parseFromString(text, 'text/html').body.textContent;
    // Words are separated by Unicode separators, control characters, and em- or en- dashes.
    return text.split(/[\p{Z}\p{Cc}—–]+/u).filter(Boolean).length;
};

/**
 * Get the warning to show if the number of words is outside the word limits.
 *
 * An empty response gets no warning, because it is treated as unanswered, not invalid.
 *
 * @param {Number} count The number of words.
 * @param {Number} minWords The minimum number of words, or 0 if there is no minimum.
 * @param {Number} maxWords The maximum number of words, or 0 if there is no maximum.
 * @returns {Promise<String>} The warning, or an empty string.
 */
const getWarning = async(count, minWords, maxWords) => {
    if (count === 0) {
        return '';
    }
    if (maxWords && count > maxWords) {
        return getString('wordlimitover', 'qtype_essay', maxWords);
    }
    if (count < minWords) {
        return getString('wordlimitunder', 'qtype_essay', minWords);
    }
    return '';
};

/**
 * Wait for the TinyMCE editor for a textarea to be ready.
 *
 * @param {String} textareaId The id of the textarea that the editor replaces.
 * @returns {Promise<Object|null>} The editor, or null if the textarea does not use TinyMCE.
 */
const getTinyEditor = async(textareaId) => {
    let getInstanceForElementId;
    try {
        ({getInstanceForElementId} = await import('editor_tiny/editor'));
    } catch (error) {
        // TinyMCE is not available, e.g. it has been disabled.
        return null;
    }
    for (let attempt = 0; attempt < EDITOR_POLL_ATTEMPTS; attempt++) {
        const editor = getInstanceForElementId(textareaId);
        if (editor) {
            return editor;
        }
        await new Promise(resolve => setTimeout(resolve, EDITOR_POLL_INTERVAL));
    }
    return null;
};

/**
 * Set up the live word count and word limit warning for a response.
 *
 * @param {String} countId The id of the element containing the word count, or '' if there is no count.
 * @param {String} warningId The id of the element containing the word limit warning, or '' if there are no limits.
 * @param {String} inputId The id of the textarea holding the response.
 * @param {Number} minWords The minimum number of words, or 0 if there is no minimum.
 * @param {Number} maxWords The maximum number of words, or 0 if there is no maximum.
 * @param {Boolean} useTiny Whether the response is typed into TinyMCE.
 */
export const init = async(countId, warningId, inputId, minWords, maxWords, useTiny = false) => {
    const textarea = document.getElementById(inputId);
    if (!textarea) {
        return;
    }
    const counter = countId ? document.getElementById(countId)?.querySelector(SELECTORS.WORD_COUNT) : null;
    const warning = warningId ? document.getElementById(warningId) : null;
    const warningBox = warning ? warning.querySelector(SELECTORS.WORD_LIMIT_BOX) : null;
    const warningMessage = warning ? warning.querySelector(SELECTORS.WORD_LIMIT_MESSAGE) : null;

    // Each update waits for strings, so an update for an earlier change could finish after a later one.
    // Only the latest update is shown.
    let latestUpdate = 0;
    const update = async(text) => {
        const thisUpdate = ++latestUpdate;
        const count = countWords(text);
        const [countText, message] = await Promise.all([
            counter ? getString(count === 1 ? 'wordcountone' : 'wordcountmany', 'qtype_essay', count) : '',
            warningMessage ? getWarning(count, minWords, maxWords) : '',
        ]);
        if (thisUpdate !== latestUpdate) {
            return;
        }
        if (counter) {
            counter.textContent = countText;
        }
        // Only change the warning when needed, so that screen readers do not announce it repeatedly.
        // The box is hidden when there is no warning, because an empty box would still show its background.
        if (warningMessage && warningMessage.textContent !== message) {
            warningMessage.textContent = message;
            warningBox?.classList.toggle('d-none', message === '');
        }
    };

    // A plain text response, or an HTML response in the plain text area editor, is typed straight into the textarea.
    textarea.addEventListener('input', () => update(textarea.value));

    // Atto copies the response to the textarea, and triggers a change event, each time the student types.
    // Other editors may only do so when they lose focus.
    textarea.addEventListener('change', () => update(textarea.value));

    // TinyMCE only copies the response to the textarea now and then, so follow the editor itself.
    if (useTiny) {
        const editor = await getTinyEditor(inputId);
        if (editor) {
            editor.on('input change undo redo SetContent', () => update(editor.getContent()));
        }
    }
};
