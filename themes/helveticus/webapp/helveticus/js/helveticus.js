/*
 * Licensed to the Apache Software Foundation (ASF) under one
 * or more contributor license agreements.  See the NOTICE file
 * distributed with this work for additional information
 * regarding copyright ownership.  The ASF licenses this file
 * to you under the Apache License, Version 2.0 (the
 * "License"); you may not use this file except in compliance
 * with the License.  You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied.  See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */

function showHideUserPref() {
    const userPref = document.getElementById("user-details");

    if (userPref.style.display == "none") {
        userPref.style.display = "flex";
    } else {
        userPref.style.display = "none";
    }
}

function selectOrgaOK(orgaName) {
    const selectOrga = document.getElementById("orga" + orgaName);
    const currentModal = document.getElementById("selectOrga");
    selectOrga.click();
    currentModal.style.visibility = "hidden";
}

function initAppNavOverflow(appNavigation) {
    const menuList = appNavigation.querySelector(":scope > ul > li > ul") || appNavigation.querySelector(":scope > ul");
    if (!menuList) {
        return;
    }

    const overflowItem = document.createElement("li");
    overflowItem.id = "app-nav-overflow";
    overflowItem.style.display = "none";

    const toggleLink = document.createElement("a");
    toggleLink.href = "javascript:void(0);";
    toggleLink.className = "app-nav-overflow-toggle";
    toggleLink.setAttribute("aria-label", "More navigation items");
    toggleLink.setAttribute("aria-expanded", "false");
    toggleLink.innerHTML = '<span>More</span><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 9l6 6 6-6"/></svg>';

    const overflowList = document.createElement("ul");
    overflowList.id = "app-nav-overflow-list";

    overflowItem.appendChild(toggleLink);
    overflowItem.appendChild(overflowList);
    menuList.appendChild(overflowItem);

    function updateOverflow() {
        while (overflowList.firstChild) {
            menuList.insertBefore(overflowList.firstChild, overflowItem);
        }
        overflowItem.style.display = "none";
        overflowItem.classList.remove("has-selected", "open");
        toggleLink.setAttribute("aria-expanded", "false");

        if (menuList.scrollWidth <= menuList.clientWidth + 1) {
            return;
        }

        overflowItem.style.display = "block";
        while (menuList.scrollWidth > menuList.clientWidth + 1) {
            const candidate = overflowItem.previousElementSibling;
            if (!candidate) {
                break;
            }
            overflowList.insertBefore(candidate, overflowList.firstChild);
        }

        if (overflowList.children.length === 0) {
            overflowItem.style.display = "none";
            return;
        }

        if (overflowList.querySelector("li.selected")) {
            overflowItem.classList.add("has-selected");
        }
    }

    toggleLink.addEventListener("click", function (event) {
        event.preventDefault();
        event.stopPropagation();
        const isOpen = overflowItem.classList.toggle("open");
        toggleLink.setAttribute("aria-expanded", isOpen ? "true" : "false");
    });

    document.addEventListener("click", function (event) {
        if (!overflowItem.contains(event.target)) {
            overflowItem.classList.remove("open");
            toggleLink.setAttribute("aria-expanded", "false");
        }
    });

    let resizeFrame = null;
    window.addEventListener("resize", function () {
        if (resizeFrame) {
            cancelAnimationFrame(resizeFrame);
        }
        resizeFrame = requestAnimationFrame(updateOverflow);
    });

    updateOverflow();
}

function placeAppHeaderSwitcher() {
    const appHeaderSwitcher = document.getElementById("app-header-switcher");
    const appNavigation = document.getElementById("app-navigation");
    if (!appHeaderSwitcher) {
        return;
    }

    if (appNavigation) {
        if (appHeaderSwitcher.parentNode !== appNavigation) {
            appNavigation.insertBefore(appHeaderSwitcher, appNavigation.firstChild);
        }
        if (!appNavigation.dataset.overflowInitialized) {
            appNavigation.dataset.overflowInitialized = "true";
            initAppNavOverflow(appNavigation);
        }
    } else if (document.readyState !== "loading") {
        appHeaderSwitcher.classList.add("show-top-app-switcher");
    }
}

placeAppHeaderSwitcher();

document.addEventListener("DOMContentLoaded", function () {
    placeAppHeaderSwitcher();

    const checkboxs = document.querySelectorAll('input[type=checkbox]');
    const radios = document.querySelectorAll('input[type=radio]');
    const lefts = document.querySelectorAll('.lefthalf');

    checkboxs.forEach(checkbox => {
        checkbox.parentNode.classList.add('has-checkbox');
    });
    radios.forEach(radio => {
        radio.parentNode.classList.add('has-radio');
    });
    lefts.forEach(left => {
        left.parentNode.classList.add('screenlet-flex');
    });
});