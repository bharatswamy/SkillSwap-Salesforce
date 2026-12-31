
import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getActiveSkillOfferings from '@salesforce/apex/SkillSwapService.getActiveSkillOfferings';

export default class SkillBrowser extends LightningElement {

    allOfferings = [];
    filteredOfferings = [];

    searchTerm = '';
    selectedCategory = 'All';
    sortOrder = 'asc';

    isLoading = true;
    errorMessage;

    currentPage = 1;
    pageSize = 6;

    wiredOfferingsResult;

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

    sortOptions = [
        { label: 'Skill Name: A to Z', value: 'asc' },
        { label: 'Skill Name: Z to A', value: 'desc' }
    ];

    @wire(getActiveSkillOfferings)
    wiredOfferings(result) {

        this.wiredOfferingsResult = result;

        const { error, data } = result;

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
                error.body?.message ||
                'Unable to load skill offerings.';
        }
    }

    handleSearch(event) {
        this.searchTerm = event.target.value.toLowerCase();
        this.currentPage = 1;
        this.applyFilters();
    }

    handleCategoryChange(event) {
        this.selectedCategory = event.detail.value;
        this.currentPage = 1;
        this.applyFilters();
    }

    handleSortChange(event) {
        this.sortOrder = event.detail.value;
        this.currentPage = 1;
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

        if (this.currentPage > this.totalPages) {
            this.currentPage = Math.max(1, this.totalPages);
        }
    }

    get sortedOfferings() {

        return [...this.filteredOfferings].sort((a, b) => {

            const nameA = a.skillName.toLowerCase();
            const nameB = b.skillName.toLowerCase();

            if (this.sortOrder === 'asc') {
                return nameA.localeCompare(nameB);
            }

            return nameB.localeCompare(nameA);
        });
    }

    get paginatedOfferings() {

        const startIndex = (this.currentPage - 1) * this.pageSize;
        const endIndex = startIndex + this.pageSize;

        return this.sortedOfferings.slice(startIndex, endIndex);
    }

    get totalPages() {
        return Math.ceil(
            this.filteredOfferings.length / this.pageSize
        );
    }

    get hasOfferings() {
        return this.filteredOfferings.length > 0;
    }

    get showNoResults() {
        return !this.isLoading &&
            !this.errorMessage &&
            this.filteredOfferings.length === 0;
    }

    get showPagination() {
        return this.totalPages > 1;
    }

    get isPreviousDisabled() {
        return this.currentPage <= 1;
    }

    get isNextDisabled() {
        return this.currentPage >= this.totalPages;
    }

    get startRecord() {
        if (!this.hasOfferings) {
            return 0;
        }

        return (this.currentPage - 1) * this.pageSize + 1;
    }

    get endRecord() {
        return Math.min(
            this.currentPage * this.pageSize,
            this.filteredOfferings.length
        );
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
        }
    }

    async handleRefresh() {

        if (!this.wiredOfferingsResult) {
            return;
        }

        this.isLoading = true;
        this.errorMessage = undefined;

        try {
            await refreshApex(this.wiredOfferingsResult);
        } catch (error) {

            this.isLoading = false;

            this.errorMessage =
                error.body?.message ||
                'Unable to refresh skill offerings.';
        }
    }
}
