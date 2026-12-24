
import { LightningElement, wire } from 'lwc';
import getActiveSkillOfferings from '@salesforce/apex/SkillSwapService.getActiveSkillOfferings';

export default class SkillBrowser extends LightningElement {
    allOfferings = [];
    filteredOfferings = [];
    searchTerm = '';
    selectedCategory = 'All';
    isLoading = true;
    errorMessage;

    categoryOptions = [
        { label: 'All Categories', value: 'All' },
        { label: 'Technology', value: 'Technology' },
        { label: 'Programming', value: 'Programming' },
        { label: 'Design', value: 'Design' },
        { label: 'Business', value: 'Business' },
        { label: 'Marketing', value: 'Marketing' },
        { label: 'Communication', value: 'Communication' },
        { label: 'Data Science', value: 'Data Science' },
        { label: 'Other', value: 'Other' }
    ];

    @wire(getActiveSkillOfferings)
    wiredOfferings({ error, data }) {
        this.isLoading = false;

        if (data) {
            this.allOfferings = data.map(item => ({
                id: item.Id,
                skillName: item.Skill__r ? item.Skill__r.Name : 'Skill',
                category: item.Skill__r ? item.Skill__r.Category__c : '',
                proficiency: item.Proficiency_Level__c,
                availability: item.Availability__c,
                providerName: item.Owner ? item.Owner.Name : 'Provider'
            }));

            this.errorMessage = undefined;
            this.applyFilters();
        } else if (error) {
            this.allOfferings = [];
            this.filteredOfferings = [];
            this.errorMessage =
                error.body?.message || 'Unable to load skill offerings.';
        }
    }

    handleSearch(event) {
        this.searchTerm = event.target.value.toLowerCase();
        this.applyFilters();
    }

    handleCategoryChange(event) {
        this.selectedCategory = event.detail.value;
        this.applyFilters();
    }

    applyFilters() {
        const search = this.searchTerm;

        this.filteredOfferings = this.allOfferings.filter(item => {
            const matchesCategory =
                this.selectedCategory === 'All' ||
                item.category === this.selectedCategory;

            const searchableText = [
                item.skillName,
                item.category,
                item.proficiency,
                item.providerName
            ].join(' ').toLowerCase();

            const matchesSearch = searchableText.includes(search);

            return matchesCategory && matchesSearch;
        });
    }

    get hasOfferings() {
        return this.filteredOfferings.length > 0;
    }

    get showNoResults() {
        return !this.isLoading &&
            !this.errorMessage &&
            this.filteredOfferings.length === 0;
    }
}
