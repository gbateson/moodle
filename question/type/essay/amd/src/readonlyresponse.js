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
 * Make a read-only response to an essay question as tall as the response.
 *
 * @module     qtype_essay/readonlyresponse
 * @copyright  2026 Gordon Bateson
 * @license    http://www.gnu.org/copyleft/gpl.html GNU GPL v3 or later
 */

/**
 * Make a read-only textarea as tall as its content, plus a little space below.
 *
 * @param {String} textareaId The id of the textarea.
 */
export const init = (textareaId) => {
    const textarea = document.getElementById(textareaId);
    if (!textarea) {
        return;
    }
    const fit = () => {
        textarea.style.height = 'auto';
        // The height is 0 if the textarea is hidden, so then keep its normal height.
        if (textarea.scrollHeight > 0) {
            textarea.style.height = `calc(${textarea.scrollHeight}px + 1rem)`;
        } else {
            textarea.style.height = '';
        }
    };
    fit();
    // The text wraps differently when the page width changes.
    window.addEventListener('resize', fit);
};
