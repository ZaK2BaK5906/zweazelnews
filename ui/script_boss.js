// Boss Tablet
const bossTablet = document.getElementById('bossTablet');
const employeesList = document.getElementById('employeesList');

// Add to message listener (append to existing listeners)
window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.type === 'openBossTablet') {
        openBossTablet(data.employees);
    } else if (data.type === 'closeBossTablet') {
        bossTablet.classList.add('hidden');
    }
});

function openBossTablet(employees) {
    bossTablet.classList.remove('hidden');
    employeesList.innerHTML = '';

    if (!employees || employees.length === 0) {
        employeesList.innerHTML = '<div class="no-employees">Aucun employé trouvé</div>';
        return;
    }

    employees.forEach(function(employee) {
        const card = document.createElement('div');
        card.className = 'employee-card';

        const canPromote = employee.grade < 3; // Max grade before boss
        const canDemote = employee.grade > 0;

        card.innerHTML = `
            <div class="employee-info">
                <div class="employee-name">${employee.firstname} ${employee.lastname}</div>
                <div class="employee-grade">${employee.gradeName}</div>
            </div>
            <div class="employee-actions">
                <button class="btn-action btn-promote" onclick="promoteEmployee('${employee.identifier}', ${employee.grade})" ${canPromote ? '' : 'disabled'}>
                    ⬆️ Promouvoir
                </button>
                <button class="btn-action btn-demote" onclick="demoteEmployee('${employee.identifier}', ${employee.grade})" ${canDemote ? '' : 'disabled'}>
                    ⬇️ Rétrograder
                </button>
                <button class="btn-action btn-fire" onclick="fireEmployee('${employee.identifier}', '${employee.firstname} ${employee.lastname}')">
                    ❌ Licencier
                </button>
            </div>
        `;

        employeesList.appendChild(card);
    });
}

function closeBossTablet() {
    fetch('https://' + GetParentResourceName() + '/closeBossTablet', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({})
    });
}

function promoteEmployee(identifier, currentGrade) {
    fetch('https://' + GetParentResourceName() + '/promoteEmployee', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
            identifier: identifier,
            grade: currentGrade
        })
    });
}

function demoteEmployee(identifier, currentGrade) {
    fetch('https://' + GetParentResourceName() + '/demoteEmployee', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
            identifier: identifier,
            grade: currentGrade
        })
    });
}

function fireEmployee(identifier, name) {
    if (confirm(`Êtes-vous sûr de vouloir licencier ${name} ?`)) {
        fetch('https://' + GetParentResourceName() + '/fireEmployee', {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({
                identifier: identifier
            })
        });
    }
}

// ESC to close tablet
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && !bossTablet.classList.contains('hidden')) {
        closeBossTablet();
    }
});
