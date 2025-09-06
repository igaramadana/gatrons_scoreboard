window.addEventListener("message", (event) => {
  switch (event.data.action) {
    case "open":
      Open(event.data);
      break;
    case "close":
      Close();
      break;
    case "setup":
      Setup(event.data);
      break;
  }
});

// Close scoreboard dengan ESC
document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    Close();
  }
});

// Close scoreboard ketika klik di luar area tablet
document.addEventListener('mousedown', (event) => {
  const tabletContainer = document.querySelector('.tablet-container');
  if (tabletContainer && !event.target.closest('.tablet-container > *')) {
    Close();
  }
});

const Open = (data) => {
  $(".tablet-container").fadeIn(150);
  
  // Update player counts
  $("#total-players").text(data.players + "/" + data.maxPlayers);
  
  // Update job counts - tampilkan SEMUA job meskipun 0
  if (data.jobCounts) {
    let totalActive = 0;
    const jobIcons = {
      police: "fa-shield-alt",
      ambulance: "fa-ambulance",
      mechanic: "fa-wrench",
      taxi: "fa-taxi",
      delivery: "fa-box",
      lawyer: "fa-gavel",
      government: "fa-landmark",
      firefighter: "fa-fire-extinguisher",
      banker: "fa-money-bill-wave",
      realestate: "fa-home",
      reporter: "fa-microphone",
      garbage: "fa-trash",
      bus: "fa-bus",
      judge: "fa-balance-scale",
      cardealer: "fa-car"
    };
    
    const jobNames = {
      police: "Polisi",
      ambulance: "EMS",
      mechanic: "Mekanik",
      taxi: "Taksi",
      delivery: "Kurir",
      lawyer: "Pengacara",
      government: "Pemerintah",
      firefighter: "Pemadam Kebakaran",
      banker: "Bankir",
      realestate: "Agen Properti",
      reporter: "Reporter",
      garbage: "Sampah",
      bus: "Bus",
      judge: "Hakim",
      cardealer: "Dealer Mobil"
    };
    
    const jobListContainer = document.getElementById('job-list');
    jobListContainer.innerHTML = '';
    
    // Create job items untuk SEMUA job, bahkan yang count = 0
    Object.entries(data.jobCounts).forEach(([jobName, count]) => {
      totalActive += count;
      
      const jobItem = document.createElement('div');
      jobItem.className = 'job-item';
      
      // Tambahkan class khusus jika count = 0
      if (count === 0) {
        jobItem.classList.add('job-item-empty');
      }
      
      jobItem.innerHTML = `
        <div class="job-info">
          <div class="job-icon ${count === 0 ? 'job-icon-empty' : ''}">
            <i class="fas ${jobIcons[jobName] || 'fa-user'}"></i>
          </div>
          <div class="job-name ${count === 0 ? 'job-name-empty' : ''}">${jobNames[jobName] || jobName.charAt(0).toUpperCase() + jobName.slice(1)}</div>
        </div>
        <div class="job-count ${count === 0 ? 'job-count-empty' : ''}">${count}</div>
      `;
      
      jobListContainer.appendChild(jobItem);
    });
    
    // Update stats
    const totalJobs = Object.keys(data.jobCounts).length;
    $("#total-jobs").text(totalJobs);
    $("#total-active").text(totalActive);
  }
};

const Close = () => {
  $(".tablet-container").fadeOut(150);
  
  // Kirim event ke client untuk menutup scoreboard dengan benar
  fetch(`https://gatrons_scoreboard/closeScoreboard`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({})
  }).then(() => {
    // Focus kembali ke game
    $.post(`https://gatrons_scoreboard/releaseFocus`);
  });
};

const Setup = (data) => {
  // Setup untuk illegal actions jika diperlukan
};

// Function untuk menutup UI dari HTML
function closeUI() {
  Close();
}

// Export function untuk FiveM
window.closeUI = closeUI;