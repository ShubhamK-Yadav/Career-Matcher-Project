"use strict";
// Wait till the DOM is fully loaded
document.addEventListener('DOMContentLoaded', function() {
    //Share link 
    const shareLink = document.getElementById('platformShare');
    if (shareLink) {
        const obj = JSON.parse(shareLink.text);
        console.log(obj);
        shareLink.addEventListener('click', function() {
            navigator.share(obj).then(() => shareLink.text = "Share again!");
        }
        );
        shareLink.text = "Share on other platforms";
        shareLink.classList.remove('d-none');
    }
});