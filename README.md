# 🎓 EduVerse Scholarship Vault

A comprehensive blockchain-based scholarship management platform. Create, fund, apply for, and distribute scholarships through transparent governance, academic milestone tracking, and automated disbursements.

## 📚 Features

- **👥 Multi-User System**: Students, Sponsors, Reviewers, and Institutions with role-based access
- **🏆 Scholarship Programs**: Create and manage scholarship programs with customizable criteria
- **💰 Fund Management**: Transparent funding, budgeting, and disbursement tracking
- **📋 Application Processing**: Comprehensive application system with essays and achievements
- **⭐ Review System**: Qualified reviewers evaluate applications with scoring mechanisms
- **🎆 Award Distribution**: Automated award processing with milestone-based disbursements
- **📊 Academic Tracking**: Monitor student progress, GPA, and academic milestones
- **🏅 Reputation System**: Build trust through verified achievements and participation

## 🎠 How It Works

### Platform Participation
1. **💳 Registration**: Pay 15,000 µSTX fee to join with role selection
2. **📍 Profile Setup**: Academic level, institution, field of study, and GPA
3. **⭐ Reputation Building**: Start with 100 reputation points
4. **🎯 Role-based Activities**: Engage based on your educational role

### Scholarship Lifecycle
- **🏆 Program Creation**: Sponsors create scholarship programs with specific criteria
- **💰 Funding**: Sponsors fund scholarship programs with STX deposits
- **📋 Application Submission**: Students submit detailed applications with essays
- **⭐ Review Process**: Qualified reviewers score applications (0-100 scale)
- **🎆 Award Selection**: Sponsors award scholarships based on review scores
- **💸 Disbursement**: Milestone-based payments with 2.5% platform fee

### Academic Progress
- **📊 Milestone Tracking**: Students submit academic achievements and progress
- **✅ Institution Verification**: Institutions verify student milestones and GPA updates
- **🔄 Ongoing Support**: Renewable scholarships based on academic performance
- **🎯 Performance Metrics**: Track completion percentages and requirements

## 🔧 Contract Functions

### User Management

#### `register-user`
Join the EduVerse Scholarship platform.
```clarity
(register-user name user-type institution academic-level field-of-study gpa)
```
- **name**: User's name (max 256 chars)
- **user-type**: Role - "student", "sponsor", "reviewer", "institution"
- **institution**: Educational institution (max 256 chars)
- **academic-level**: Level - "high-school", "undergraduate", "graduate", "doctorate"
- **field-of-study**: Academic field (max 128 chars)
- **gpa**: GPA score (0-400, representing 0.00-4.00)
- **registration-fee**: 15,000 µSTX required

### Scholarship Program Management

#### `create-scholarship-program`
Create a new scholarship program.
```clarity
(create-scholarship-program title description funding-amount available-slots academic-level field-requirement min-gpa-requirement application-deadline-blocks renewable disbursement-schedule)
```
- **title**: Scholarship program title (max 256 chars)
- **description**: Program details and requirements (max 512 chars)
- **funding-amount**: Award amount per scholarship in µSTX
- **available-slots**: Number of scholarships available
- **academic-level**: Target academic level
- **field-requirement**: Required field of study (max 128 chars)
- **min-gpa-requirement**: Minimum GPA (0-400 scale)
- **application-deadline-blocks**: Application deadline in blocks
- **renewable**: Whether scholarship can be renewed
- **disbursement-schedule**: Payment schedule description

#### `fund-scholarship`
Fund a scholarship program with STX deposits.
```clarity
(fund-scholarship scholarship-id amount)
```
- **scholarship-id**: Program to fund
- **amount**: Funding amount in µSTX
- Only scholarship sponsors can fund their programs

### Application Process

#### `submit-scholarship-application`
Submit a scholarship application.
```clarity
(submit-scholarship-application scholarship-id essay academic-achievements extracurricular financial-need-score)
```
- **scholarship-id**: Target scholarship program
- **essay**: Application essay (max 1024 chars)
- **academic-achievements**: Academic accomplishments (max 512 chars)
- **extracurricular**: Extracurricular activities (max 512 chars)
- **financial-need-score**: Financial need rating (0-100 scale)
- Validates GPA requirements and application deadline

#### `review-scholarship-application`
Review and score scholarship applications.
```clarity
(review-scholarship-application application-id review-score)
```
- **application-id**: Application to review
- **review-score**: Score (0-100 scale)
- Only users with "reviewer" role can review applications

#### `award-scholarship`
Award scholarship to successful applicants.
```clarity
(award-scholarship application-id)
```
- **application-id**: Application to award
- Only scholarship sponsors can award scholarships
- Requires sufficient funding and reviewed application
- Updates recipient's scholarship count and reputation

### Fund Disbursement

#### `disburse-scholarship-payment`
Disburse scholarship payments to recipients.
```clarity
(disburse-scholarship-payment award-id amount)
```
- **award-id**: Scholarship award to disburse
- **amount**: Payment amount in µSTX
- **platform-fee**: 2.5% fee automatically deducted
- Validates payment doesn't exceed total award amount
- Updates disbursement status and completion percentage

### Academic Progress Tracking

#### `submit-academic-milestone`
Submit academic progress and achievements.
```clarity
(submit-academic-milestone scholarship-id milestone-type description gpa-update credits-completed)
```
- **scholarship-id**: Related scholarship program
- **milestone-type**: Type of milestone (max 64 chars)
- **description**: Achievement description (max 512 chars)
- **gpa-update**: Updated GPA (0-400 scale)
- **credits-completed**: Academic credits earned

#### `verify-academic-milestone`
Verify student academic milestones (institutions only).
```clarity
(verify-academic-milestone milestone-id)
```
- **milestone-id**: Milestone to verify
- Only users with "institution" role can verify
- Updates student's GPA and reputation (+10 points)

### Platform Management

#### `update-scholarship-status`
Activate or deactivate scholarship programs.
```clarity
(update-scholarship-status scholarship-id active)
```
- Only scholarship sponsors can update their programs

#### `verify-user`
Verify user authenticity (admin only).
```clarity
(verify-user user-principal)
```
- Awards 50 reputation points for verification

#### `deactivate-user`
Deactivate user account (admin only).
```clarity
(deactivate-user user-principal)
```

### Query Functions

#### `get-user`
Retrieve user profile and scholarship history.

#### `get-scholarship-program`
Get detailed scholarship program information.

#### `get-scholarship-application`
View application details and review status.

#### `get-scholarship-award`
Access scholarship award and disbursement information.

#### `get-platform-stats`
Get comprehensive platform metrics and statistics.

#### `check-scholarship-eligibility`
Verify if a user is eligible for a specific scholarship.

## 🛠️ Usage Examples

### Register as Student
```bash
clarinet console
(contract-call? .eduverse-scholarship-vault register-user 
  "Alex Johnson" 
  "student" 
  "MIT" 
  "undergraduate" 
  "Computer Science" 
  u350)
```

### Create Scholarship Program
```bash
(contract-call? .eduverse-scholarship-vault create-scholarship-program 
  "STEM Excellence Scholarship" 
  "Merit-based scholarship for outstanding STEM students with financial need" 
  u500000 
  u10 
  "undergraduate" 
  "Engineering" 
  u300 
  u2880 
  true 
  "Semester-based payments")
```

### Fund Scholarship Program
```bash
(contract-call? .eduverse-scholarship-vault fund-scholarship 
  u1 
  u5000000)
```

### Submit Application
```bash
(contract-call? .eduverse-scholarship-vault submit-scholarship-application 
  u1 
  "My passion for engineering began in high school when I built my first robot. Despite financial challenges, I have maintained a 3.5 GPA while working part-time to support my family. This scholarship would allow me to focus on my studies and research in sustainable energy systems." 
  "Dean's List for 3 semesters, Research Assistant in Renewable Energy Lab, Published paper on solar cell efficiency" 
  "Robotics Club President, Volunteer Math Tutor, Community Solar Panel Installation Project" 
  u85)
```

### Review Application
```bash
(contract-call? .eduverse-scholarship-vault review-scholarship-application 
  u1 
  u87)
```

### Award Scholarship
```bash
(contract-call? .eduverse-scholarship-vault award-scholarship u1)
```

### Disburse Payment
```bash
(contract-call? .eduverse-scholarship-vault disburse-scholarship-payment 
  u1 
  u125000)
```

### Submit Academic Milestone
```bash
(contract-call? .eduverse-scholarship-vault submit-academic-milestone 
  u1 
  "Semester Completion" 
  "Completed Fall 2024 semester with 15 credits and 3.7 GPA" 
  u370 
  u15)
```

### Verify Milestone
```bash
(contract-call? .eduverse-scholarship-vault verify-academic-milestone u1)
```

### Check Eligibility
```bash
(contract-call? .eduverse-scholarship-vault check-scholarship-eligibility 
  'SP2STUDENT...PRINCIPAL 
  u1)
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Installation
```bash
git clone <repository>
cd EduVerse-Scholarship-Vault
clarinet check
```

### Testing
```bash
npm install
npm test
```

## 📖 Contract Details

- **Contract Name**: `eduverse-scholarship-vault`
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Lines of Code**: 463
- **Registration Fee**: 15,000 µSTX
- **Platform Fee**: 2.5% (25/1000) on disbursements
- **Initial Reputation**: 100 points
- **GPA Scale**: 0-400 (representing 0.00-4.00)
- **Review Scale**: 0-100 points
- **Financial Need Scale**: 0-100 points

## 🛡️ Security Features

- ✅ User registration verification for all functions
- ✅ One-time registration per user
- ✅ Scholarship sponsor authorization (only sponsors can manage their programs)
- ✅ Role-based access control (reviewers, institutions, students)
- ✅ GPA validation (0-400 scale)
- ✅ Application deadline enforcement
- ✅ Funding sufficiency checks
- ✅ Award amount validation (cannot exceed funded amount)
- ✅ Milestone verification by institutions
- ✅ Admin controls for user verification and deactivation

## 💰 Economics & Governance

### Platform Revenue Sources
1. **Registration Fees**: 15,000 µSTX per new user
2. **Disbursement Fees**: 2.5% on all scholarship payments
3. **Platform Growth**: Expanding user base and scholarship programs
4. **Educational Impact**: Measurable student success outcomes

### Scholarship Economics
- **Sponsor Funding**: Direct STX deposits to scholarship programs
- **Merit-Based Distribution**: Awards based on academic performance and review scores
- **Milestone Payments**: Disbursements tied to academic progress
- **Renewable Programs**: Ongoing support for high-performing students

### Reputation System
- **Base Score**: 100 points for new users
- **Award Bonus**: +25 points for receiving scholarships
- **Milestone Bonus**: +10 points for verified academic achievements
- **Verification Bonus**: +50 points for platform verification
- **Trust Building**: Higher reputation indicates reliable participants

## 🎓 Educational Use Cases

### Student Categories
- **🏫 High School Seniors**: College preparation scholarships
- **🎓 Undergraduates**: Merit and need-based support
- **👨‍🔬 Graduate Students**: Research and advanced degree funding
- **📚 Doctorate Candidates**: Dissertation and research scholarships

### Scholarship Types
- **🎯 Merit-Based**: Academic excellence and achievement recognition
- **👥 Need-Based**: Financial assistance for deserving students
- **🔬 Field-Specific**: STEM, Arts, Business, and specialized programs
- **🌍 International**: Support for global education and exchange
- **🏅 Athletic**: Sports and competition-based scholarships
- **👥 Diversity**: Promoting inclusion and underrepresented groups

### Institutional Applications
- **🏫 Universities**: Manage institutional scholarship programs
- **🏢 Corporations**: Employee education and CSR initiatives
- **🏛️ Foundations**: Non-profit educational funding programs
- **🎯 Government**: Public sector education incentives

## 📊 Platform Analytics

Track key educational impact metrics:
- Total registered users by role and institution
- Scholarship programs created and funding levels
- Applications submitted, reviewed, and awarded
- Funds distributed and completion percentages
- Student academic progress and GPA improvements
- Milestone achievements and verification rates
- Platform reputation scores and user engagement

## 🌟 Impact & Outcomes

### Educational Benefits
- **Access Expansion**: Increased access to higher education funding
- **Merit Recognition**: Reward academic excellence and achievement
- **Progress Tracking**: Monitor student success and milestone completion
- **Transparency**: Blockchain-verified scholarship awards and progress

### Economic Benefits
- **Efficient Distribution**: Reduced overhead through automated systems
- **Direct Funding**: Connect sponsors directly with deserving students
- **Performance-Based**: Payments tied to academic achievement
- **Global Reach**: Support students worldwide through decentralized platform

### Social Impact
- **Educational Equity**: Democratized access to scholarship opportunities
- **Student Success**: Support systems for academic achievement
- **Community Building**: Connect sponsors, students, and institutions
- **Future Investment**: Building human capital and skills development

## 🚀 Future Enhancements

- **🌐 Multi-Chain Support**: Expand to other blockchain networks
- **📱 Mobile Application**: Student and sponsor mobile interfaces
- **🤖 AI Matching**: Machine learning for scholarship-student matching
- **📊 Academic Analytics**: Advanced tracking of educational outcomes
- **🔗 Institution API**: Direct integration with university systems
- **📷 Document Verification**: Blockchain-based transcript and certificate verification
- **🌍 Global Standards**: Integration with international education systems

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `clarinet check`
5. Submit a pull request

## 📄 License

This project is open source. See LICENSE file for details.

## 🆘 Support

For questions or assistance:
- Create an issue on GitHub
- Join our educational community
- Contact platform administrators
- Student support helpdesk

---

*Empowering education through blockchain-powered scholarship management* 🎓🎆
